#!/usr/bin/env python3
"""Build and run the property fuzz targets in `fuzz/`, as a smoke run or a campaign.

A full smoke run checks the roc-star SQLite reports for all models, solver
queries and properties. Each property also runs with the tracked corpus,
explicit input bounds and native allocation ceilings.

Use `--verification-only` for deterministic searches and proofs, or
`--targets NAME` to exercise one property under its supervisor.

Property suites build with `--fuzz` for libFuzzer coverage
instrumentation. Each property runs separately against its seed corpus.
A crash, a per-input timeout, a memory-limit
breach, or a run that outlives its hard deadline fails the lane; every target
still runs, and failing inputs are saved under `.roc-pdf-tmp/fuzz-artifacts/`.

`--mode smoke` (the default, and what pull-request CI runs) replays the
committed seed corpus plus a few fixed-seed generated inputs, capped at one
second of workload per target, so every target keeps building and its property
keeps executing. `--mode campaign` is the bounded search that
`.github/workflows/fuzz.yml` runs on a schedule; it never runs on a pull
request.
"""
from __future__ import annotations

import argparse
import concurrent.futures
import contextlib
import copy
import hashlib
import json
import platform
import re
import os
import shutil
import sqlite3
import subprocess
import sys
import time
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from roc_diagnostics import tolerated_warnings_only  # noqa: E402


ROOT = Path(__file__).resolve().parents[1]
ROC = os.environ.get("ROC", "roc")
WORK = ROOT / ".roc-pdf-tmp" / "fuzz"
SEEDS = ROOT / ".roc-pdf-tmp" / "fuzz-corpus"
ARTIFACTS = ROOT / ".roc-pdf-tmp" / "fuzz-artifacts"
BASELINES = ROOT / "fuzz" / "baselines"
PLATFORM_RELEASE = "0.10.0"
PLATFORM_SOURCE = "https://github.com/lukewilliamboswell/roc-star/releases/download/0.10.0/HvZo5etN2kJru2755g1baLos2sRtLGWk4YAsX8k6Lokp.tar.zst"
PLATFORM_SHA256 = "bf21eefded900c498ec7f57747d5677945eb7962887f0917b776ed1a697fbb28"
FORMAT_QUALITY = "roc-star-quality/2"
FORMAT_BASELINE = "roc-star-baseline/1"
METRIC_VERSION = "roc-star-allocations/1"
PROFILE = "llvm-fuzz"
# Cache-enabled builds can reuse procedures with different allocation behavior.
# Keep the measured build policy in the executable identity as well as the command.
BUILD_FLAGS = ("--fuzz", "--specialize=yes", "--no-cache")


# Smoke runs replay the seed corpus and then a handful of generated inputs
# from a fixed seed. `--time` caps the workload at the one-second smoke budget
# should a large corpus take longer; it ends the run normally. The hard
# deadline is separate: a target still running after it is killed and fails.
SMOKE_RUNS = 64
SMOKE_SECONDS = 1
SMOKE_SEED = 1
CAMPAIGN_RUNS = 2000
SMOKE_DEADLINE_SECONDS = 60
CAMPAIGN_DEADLINE_SECONDS = 1800

# Valid fonts are the only corpus that gets a raw-byte inspector past its
# directory layer, so the font targets are seeded from the tracked faces.
FONT_SEED_SOURCES = (
    "vendor/fonts/*.ttf",
    "tests/assets/*.ttf",
)


@dataclass(frozen=True)
class Target:
    """One independently supervised property in a shared executable."""

    name: str
    max_input_size: int
    suite: str
    corpus: str | None = None
    seed_fonts: bool = False

    @property
    def declared_name(self) -> str:
        return "roc-pdf-" + self.name.replace("_", "-")


# `max_input_size` is per target because the generators differ: the raw-byte
# inspectors consume their input directly and need room for a real font or
# image, while the structured generators encode a typed value from far fewer
# bytes and only waste time on a larger bound.
TARGETS = (
    Target("font_inspector_mutation", 524288, "font_suite", seed_fonts=True),
    Target("font_inspector_repair", 512, "font_suite"),
    Target("font_subset_roundtrip", 2048, "font_suite"),
    Target("jpeg_inspector_mutation", 65536, "document_suite", corpus="tests/assets/jpeg-fuzz-corpus"),
    Target("facade_output_equivalence", 4096, "document_suite"),
    Target("associated_files", 256, "document_suite"),
    Target("fixed_figure", 32, "document_suite"),
    Target("first_citation_footnotes", 48, "document_suite"),
    Target("fillable_text_fields", 48, "document_suite"),
    Target("fillable_checkboxes", 48, "document_suite"),
    Target("table_spans", 128, "document_suite"),
    Target("anchored_figure", 32, "document_suite"),
    Target("facade_structure", 4096, "document_suite"),
    Target("navigation_property", 4096, "document_suite"),
    Target("registry_property", 4096, "document_suite"),
    Target("theme_options", 4096, "document_suite"),
    Target("profile_output", 32, "public_suite"),
    Target("inter_latin", 32, "public_suite"),
    Target("international_text", 32, "document_suite"),
    Target("generated_navigation", 32, "public_suite"),
)


class LaneFailure(Exception):
    pass


class CommandFailed(LaneFailure):
    def __init__(self, returncode: int, command: str):
        super().__init__(f"failed ({returncode}): {command}")
        self.returncode = returncode


def compiler_version() -> str:
    version = subprocess.check_output([ROC, "version"], text=True).strip()
    pin = (ROOT / ".roc-version").read_text().strip()
    if version != f"Roc compiler version {pin}":
        raise SystemExit(f"Expected Roc {pin}, got {version}")
    return version


MODEL_SUITE = "verification_suite"
PROOF_SUITE = "proof_suite"
VERIFICATION_MODES = {MODEL_SUITE: "dev", PROOF_SUITE: "speed"}

# Keep this inventory independent of the Roc app. Removing an import and
# its target must fail even if the remaining suite runs to completion.
MODELS = """
    anchored-figure appearance-transparency associated-files bibliography column-flow
    content-scope continuation-pagination document-builder fixed-page-order footnote-pagination
    form-ambient-transparency generated-contents graphics-transform grouping-containment
    heading-family index-terms inter-latin international-coverage international-line link-region
    outline page-break page-label reference-wrap resource-graph stabilization stream-seal
    table-header table-span-pagination table-spanning-headers tagged-stream-owners widget-forms
""".split()
PROOFS = """
    advance-limit checkbox-fit compressed-slot dense-span direct-offset footnote-fit
    latin-span page-child-spans page-group-count text-widget-fit
""".split()
WITNESSES = ("advance-overflow", "wrapped-span")


def suite_members(suite: str) -> dict[str, str]:
    if suite == MODEL_SUITE:
        return {f"roc-pdf-model-{name}": "model" for name in MODELS}
    if suite == PROOF_SUITE:
        return {
            **{f"roc-pdf-solve-{name}": "prove" for name in PROOFS},
            **{f"roc-pdf-solve-{name}": "find" for name in WITNESSES},
        }
    return {target.declared_name: "fuzz" for target in TARGETS if target.suite == suite}


def validate_suite_inventory(suite: str, names: list[str], *, listing: bool = False) -> None:
    # --list-targets prints a tab and the target kind for non-fuzz members.
    suffix = {MODEL_SUITE: "\tmodel explore", PROOF_SUITE: "\tsolve"}.get(suite, "") if listing else ""
    expected = sorted(name + suffix for name in suite_members(suite))
    if sorted(names) != expected:
        raise LaneFailure(f"{suite}: executable inventory differs: expected {expected}, got {names}")


def validate_platform_header(source: str) -> None:
    declared = re.findall(r'\bstar\s*:\s*platform\s*"([^"]+)"', source)
    if declared != [PLATFORM_SOURCE]:
        raise LaneFailure("application platform header differs from the bound roc-star platform")


def validate_build_identity(recorded: dict, expected: dict, binary_sha256: str) -> None:
    if recorded != {**expected, "binary_sha256": binary_sha256}:
        raise LaneFailure("recorded executable is stale or modified; rebuild before measuring, checking or accepting")


def run(command: list[str], *, cwd: Path = ROOT, deadline: float | None = None, log_path: Path | None = None) -> None:
    printable = " ".join(str(part) for part in command)
    try:
        result = subprocess.run(
            command,
            cwd=cwd,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            timeout=deadline,
        )
    except subprocess.TimeoutExpired as error:
        output = error.stdout or ""
        sys.stdout.write(output if isinstance(output, str) else output.decode(errors="replace"))
        raise LaneFailure(f"exceeded the {deadline:.0f}s hard deadline: {printable}") from None
    if log_path is not None:
        log_path.write_text(result.stdout)
    sys.stdout.write(result.stdout)
    sys.stdout.flush()
    if result.returncode == 0:
        return
    # Warnings located in a downloaded package are the only tolerated ones
    # (see scripts/roc_diagnostics.py).
    if result.returncode == 2 and tolerated_warnings_only(result.stdout):
        return
    raise CommandFailed(result.returncode, printable)


def seed_font_corpus() -> Path:
    """Copy the tracked faces into an ignored directory libFuzzer can own.

    libFuzzer writes newly interesting inputs back into the corpus directory it
    is given, so it must never be pointed at tracked files.
    """
    corpus = SEEDS / "fonts"
    if corpus.exists():
        shutil.rmtree(corpus)
    corpus.mkdir(parents=True)
    count = 0
    for pattern in FONT_SEED_SOURCES:
        for source in sorted(ROOT.glob(pattern)):
            shutil.copyfile(source, corpus / source.name)
            count += 1
    if count == 0:
        raise SystemExit(f"no font seeds matched {FONT_SEED_SOURCES}")
    return corpus


def corpus_for(target: Target) -> Path:
    if target.seed_fonts:
        return seed_font_corpus()
    if target.corpus is not None:
        # A tracked corpus is copied for the same reason: the run would
        # otherwise deposit generated inputs beside the manifested assets and
        # break the provenance closure check.
        tracked = ROOT / target.corpus
        if not tracked.is_dir():
            raise SystemExit(f"{target.name}: missing corpus {target.corpus}")
        corpus = SEEDS / target.name
        if corpus.exists():
            shutil.rmtree(corpus)
        shutil.copytree(tracked, corpus)
        return corpus
    corpus = SEEDS / target.name
    corpus.mkdir(parents=True, exist_ok=True)
    return corpus


@dataclass(frozen=True)
class Budget:
    """One target's search limits and its independent supervisor deadline."""

    runs: int | None
    seconds: int | None
    seed: int | None
    deadline: float


def host_target(container: str | None) -> str:
    if container is not None or (sys.platform.startswith("linux") and platform.machine() == "x86_64"):
        return "x64musl"
    if sys.platform == "darwin" and platform.machine() == "arm64":
        return "arm64mac"
    raise SystemExit("roc-star evidence supports Apple Silicon macOS and Linux x86-64")


def source_digest(suite: str) -> str:
    """Include the package and the target's actual local source/asset closure."""
    paths = set((ROOT / "package").rglob("*.roc"))
    pending = [ROOT / "fuzz" / f"{suite}.roc", *paths]
    paths = {ROOT / ".roc-version"}
    while pending:
        path = pending.pop().resolve()
        if path in paths:
            continue
        paths.add(path)
        if path.suffix != ".roc":
            continue
        source = path.read_text()
        for relative in re.findall(r'^import "([^"]+)"', source, re.MULTILINE):
            pending.append(path.parent / relative)
        for module in re.findall(r'^import ([A-Z][A-Za-z0-9_]*)(?:\s|$)', source, re.MULTILINE):
            local = path.parent / f"{module}.roc"
            if local.is_file():
                pending.append(local)
    digest = hashlib.sha256()
    for path in sorted(paths):
        digest.update(path.relative_to(ROOT).as_posix().encode() + b"\0")
        digest.update(path.read_bytes())
    return digest.hexdigest()


def build_suite(suite: str, host: str, compiler: str, no_build: bool, *, log_dir: Path) -> Path:
    source = ROOT / "fuzz" / f"{suite}.roc"
    validate_platform_header(source.read_text())
    directory = WORK / host
    directory.mkdir(parents=True, exist_ok=True)
    binary = directory / suite
    stamp = directory / f"{suite}.build.json"
    profile = VERIFICATION_MODES.get(suite, PROFILE)
    flags = BUILD_FLAGS if profile == PROFILE else (f"--opt={profile}", "--specialize=yes", "--no-cache")
    identity = {"source_sha256": source_digest(suite), "compiler": compiler, "target": host,
                "platform_sha256": PLATFORM_SHA256, "profile": profile,
                "build_flags": list(flags)}
    if no_build:
        if not binary.is_file() or not stamp.is_file():
            raise LaneFailure(f"{suite}: --no-build needs a prior recorded build")
        validate_build_identity(json.loads(stamp.read_text()), identity, hashlib.sha256(binary.read_bytes()).hexdigest())
    else:
        print(f"BUILD {suite} ({host})", flush=True)
        command = [shutil.which(ROC) or ROC, "build", *flags, str(source.relative_to(ROOT)),
                   f"--target={host}", f"--output={binary}"]
        receipt_path = log_dir / f"{suite}.build.json"
        receipt = {"argv": command, "working_directory": str(ROOT), "outcome": "started"}
        receipt_path.write_text(json.dumps(receipt, indent=2) + "\n")
        run(command, log_path=log_dir / f"{suite}.build.log")
        if source_digest(suite) != identity["source_sha256"]:
            raise LaneFailure(f"{suite}: source changed during compilation; rebuild before checking or accepting")
        recorded = {**identity, "binary_sha256": hashlib.sha256(binary.read_bytes()).hexdigest()}
        stamp.write_text(json.dumps(recorded, indent=2) + "\n")
        receipt.update(outcome="passed", stamp=recorded)
        receipt_path.write_text(json.dumps(receipt, indent=2) + "\n")
    return binary


def invocation(binary: Path, arguments: list[str], container: str | None) -> list[str]:
    command = [str(binary), *arguments]
    if container is None:
        return command
    return ["docker", "run", "--rm", "--platform", "linux/amd64", "--volume", f"{ROOT}:{ROOT}",
            "--workdir", str(ROOT), container, *command]


def validate_report(report: dict, target: Target, host: str, command: str, *, provenance: dict, configuration: dict, baseline: str, exceeded: bool = False) -> None:
    """Validate the supervisor report for the selected phase."""
    baseline_status = {"accept": ("accepted",), "check": ("matched", "improved"),
                       "run": ("matched", "improved"), "explore": ("not_checked",)}
    expected = {"format": FORMAT_QUALITY, "metric_version": METRIC_VERSION,
                "target": target.declared_name, "host_target": host,
                "profile": PROFILE, "command": command,
                "outcome": "finding" if exceeded else "passed"}
    for key, value in expected.items():
        if report.get(key) != value:
            raise LaneFailure(f"{target.name}: report {key}: expected {value!r}, got {report.get(key)!r}")
    allowed_statuses = ("exceeded",) if exceeded else baseline_status[command]
    if report.get("baseline_status") not in allowed_statuses:
        raise LaneFailure(f"{target.name}: unexpected baseline status {report.get('baseline_status')!r}")
    if exceeded:
        comparison = report.get("baseline_comparison", {})
        if not comparison.get("exceeded") or comparison.get("changed_examples") != []:
            raise LaneFailure(f"{target.name}: supervisor found changes beyond allocation ceilings")
        exploration = report.get("exploration", {})
        if (exploration.get("status") != "skipped" or exploration.get("skipped_reason") != "baseline_exceeded"
                or exploration.get("attempted") != 0 or exploration.get("accepted") != 0):
            raise LaneFailure(f"{target.name}: exploration was interrupted by a property failure")
    for key, value in {"provenance": provenance, "configuration": configuration, "baseline_path": baseline}.items():
        if report.get(key) != value:
            raise LaneFailure(f"{target.name}: report {key} differs from the requested invocation")
    if report.get("preparation", {}).get("status") != "passed":
        raise LaneFailure(f"{target.name}: example preparation did not complete")
    examples = report.get("examples")
    if command == "explore" and examples != []:
        raise LaneFailure(f"{target.name}: exploration returned an unexpected witness inventory")
    if command != "explore" and not examples:
        raise LaneFailure(f"{target.name}: declared regression inventory is empty")
    for example in examples:
        if example.get("outcome") != "passed" or any(example.get(key) is not True for key in
                                                   ("metric_valid", "trace_rules_passed", "capture_complete")):
            raise LaneFailure(f"{target.name}: incomplete or failed example {example.get('name')}")
        if not example.get("observations"):
            raise LaneFailure(f"{target.name}: example has no allocator observations")
    if report.get("configuration", {}).get("leak_detection") is not True:
        raise LaneFailure(f"{target.name}: invocation leak checking is disabled")
    if command in ("run", "explore") and not exceeded:
        exploration = report.get("exploration", {})
        if exploration.get("status") != "passed" or exploration.get("accepted", 0) == 0:
            raise LaneFailure(f"{target.name}: exploration did not exercise any accepted input")


def validate_allocation_ratchet(baseline: dict, report: dict) -> None:
    target = report["target"]
    entries = [entry for entry in baseline["entries"] if entry["host_target"] == report["host_target"]
               and entry["profile"] == report["profile"] and entry["metric_version"] == report["metric_version"]]
    if baseline["format"] != FORMAT_BASELINE or baseline["target"] != target or len(entries) != 1:
        raise LaneFailure(f"{target}: the reviewed native allocation baseline is missing")
    reference = entries[0]
    reviewed = {example["name"]: example for example in reference["examples"]}
    actual = {example["name"]: example for example in report["examples"]}
    if (reviewed.keys() != actual.keys() or len(reviewed) != len(reference["examples"])
            or len(actual) != len(report["examples"])):
        raise LaneFailure(f"{target}: the named witness inventory changed")

    boundary = ("entry_live_allocs", "entry_live_bytes", "exit_live_allocs", "exit_live_bytes")
    metrics = set(boundary) | {"allocs", "reallocs", "deallocs", "requested_bytes", "peak_live_bytes"}
    for name, expected in reviewed.items():
        measured = actual[name]
        context = f"{target}/{name}"
        if any(expected[key] != measured.get(key) for key in ("revision", "input_sha256")):
            raise LaneFailure(f"{context}: the named input changed")
        before = expected["observations"]
        after = measured["observations"]
        if len(before) != len(after):
            raise LaneFailure(f"{context}: allocation regions changed")
        for old, new in zip(before, after):
            if dict(old, stats={}) != dict(new, stats={}) or new.get("complete") is not True:
                raise LaneFailure(f"{context}: allocation region or measurement boundary changed")
            a, b = old["stats"], new["stats"]
            if any(set(stats) != metrics or any(type(value) is not int or value < 0 for value in stats.values())
                   for stats in (a, b)):
                raise LaneFailure(f"{context}: invalid allocation metrics")
            if any(b[key] != a[key] for key in boundary):
                raise LaneFailure(f"{context}: live allocations or bytes at the measurement boundary changed")
            if any(stats["entry_live_allocs"] + stats["allocs"] - stats["deallocs"] != stats["exit_live_allocs"]
                   for stats in (a, b)):
                raise LaneFailure(f"{context}: inconsistent allocation and deallocation counts")
            old_events, new_events = a["allocs"] + a["reallocs"], b["allocs"] + b["reallocs"]
            if new_events > old_events:
                raise LaneFailure(f"{context}: allocation events {new_events} exceed the ceiling of {old_events}")
            for key in ("requested_bytes", "peak_live_bytes"):
                if b[key] * 10 > a[key] * 11:
                    raise LaneFailure(f"{context}: {key} {b[key]} exceeds 110% of {a[key]}")


def fuzz_target(target: Target, binary: Path, budget: Budget, timeout: int, memory_limit: int,
                *, host: str, container: str | None, command: str, report_root: Path,
                compiler: str, revision: str) -> float:
    report_dir = report_root / target.name
    arguments = [command, f"--target={target.declared_name}", f"--report-dir={report_dir}", f"--baseline={BASELINES / (target.name + '.json')}",
                 f"--profile={PROFILE}", f"--timeout={timeout}", f"--source-revision={revision}",
                 f"--roc-version={compiler}", f"--platform-release={PLATFORM_RELEASE}",
                 f"--platform-sha256={PLATFORM_SHA256}"]
    provenance = {"source_revision": revision, "roc_version": compiler,
                  "platform_release": PLATFORM_RELEASE, "platform_sha256": PLATFORM_SHA256}
    configuration = {"invocation_deadline_ms": timeout * 1000, "campaign_deadline_ms": None,
                     "leak_detection": True, "detailed_capture": False, "corpus": None, "exploration_options": [],
                     "performance_options": []}
    if command == "run":
        corpus = corpus_for(target)
        configuration["corpus"] = str(corpus)
        configuration["campaign_deadline_ms"] = (budget.seconds + timeout + 5) * 1000 if budget.seconds else None
        native_options = [f"-timeout={timeout}"]
        arguments.append(str(corpus))
        if budget.runs is not None:
            native_options.append(f"-runs={budget.runs}")
            arguments.append(f"--runs={budget.runs}")
        native_options.extend([f"-max_total_time={budget.seconds or 0}",
                               f"-max_len={target.max_input_size}", f"-rss_limit_mb={memory_limit}"])
        if budget.seed is not None:
            native_options.append(f"-seed={budget.seed}")
        # The pinned supervisor explicitly records its default timeout in addition
        # to the supplied timeout option. Preserve that actual effective inventory.
        if timeout == 10:
            native_options.append("-timeout=10")
        configuration["exploration_options"] = native_options
        arguments.extend([f"--time={budget.seconds or 0}",
                          f"--max-input-size={target.max_input_size}", f"--memory-limit={memory_limit}"])
        if budget.seed is not None:
            arguments.append(f"--seed={budget.seed}")
    started = time.monotonic()
    reviewed_baseline = BASELINES / (target.name + ".json")

    def read_report(directory: Path, phase: str, *, exceeded: bool = False) -> dict:
        try:
            report = json.loads((directory / "report.json").read_text())
        except (OSError, ValueError) as error:
            raise LaneFailure(f"{target.name}: unreadable supervisor report: {error}") from error
        validate_report(report, target, host, phase, provenance=provenance, configuration=configuration,
                        baseline=str(reviewed_baseline), exceeded=exceeded)
        return report

    def check_ratchet(report: dict) -> None:
        try:
            validate_allocation_ratchet(json.loads(reviewed_baseline.read_text()), report)
        except (OSError, ValueError, KeyError, TypeError) as invalid:
            raise LaneFailure(f"{target.name}: invalid ratchet evidence: {invalid}") from invalid

    try:
        run(invocation(binary, arguments, container), deadline=budget.deadline)
    except CommandFailed as error:
        if error.returncode != 1 or command == "accept":
            raise
        check_ratchet(read_report(report_dir, command, exceeded=True))
        if command == "run":
            retry_dir = report_root / "ratchet" / target.name
            retry_dir.parent.mkdir(exist_ok=True)
            retry = ["explore", *(part for part in arguments[1:] if not part.startswith("--report-dir=")),
                     f"--report-dir={retry_dir}"]
            run(invocation(binary, retry, container), deadline=max(0, budget.deadline - (time.monotonic() - started)))
            read_report(retry_dir, "explore")
        print(f"PASS {target.name}: named observations within the reviewed native ceilings", flush=True)
    else:
        report = read_report(report_dir, command)
        if command != "accept":
            check_ratchet(report)
    return time.monotonic() - started


def validate_assurance(row: sqlite3.Row | dict, expected: str) -> None:
    """A suite can complete with skipped checks, assumptions or an incomplete search."""
    if row["status"] != "verified" or row["trust_level"] != "full":
        raise LaneFailure(f"{row['name']}: {row['status']} ({row['trust_level']}), {row['evidence_summary']}")
    if expected == "model":
        valid = (row["kind"] == "model_explore" and row["model_extent"] == "Exhausted"
                 and row["verify_mode"] == "EveryStep" and row["dedup_mode"] == "Exact"
                 and row["goals_reached"] == row["goals_total"] and (row["goals_total"] or 0) > 0
                 and (row["total_states"] or 0) > 1 and row["bounded_reason"] is None)
    elif expected == "fuzz":
        valid = (row["kind"] == "fuzz" and (row["fuzz_accepted"] or 0) > 0
                 and (row["fuzz_examples_total"] or 0) > 0
                 and row["fuzz_goals_reached"] == row["fuzz_goals_total"]
                 and row["fuzz_trace_rules_passed"] == row["fuzz_trace_rules_total"])
    else:
        valid = (row["kind"] == "solve" and row["claim_count"] == 1
                 and row["query_kind"] == expected and row["vacuous"] == 0
                 and row["vacuity_ignored_claims"] == 0)
        if expected == "prove":
            valid = valid and row["verdict"] == "Proved" and row["certified_claims"] == 1
        else:
            valid = valid and row["verdict"] == "Found" and row["expect_mode"] == "Satisfiable"
    if not valid:
        raise LaneFailure(f"{row['name']}: incomplete {expected} evidence ({row['evidence_summary']})")


def validate_suite_report(db: sqlite3.Connection, suite: str, binary_sha256: str, report_root: Path) -> None:
    meta = db.execute("SELECT schema_version, status, binary_sha256 FROM run_meta").fetchall()
    if meta != [("roc-star-db/2", "completed", binary_sha256)]:
        raise LaneFailure(f"{suite}: incomplete report or wrong executable: {meta}")
    cursor = db.cursor()
    cursor.row_factory = sqlite3.Row
    results = cursor.execute("""
        SELECT summary.*, claim.query_kind, claim.verdict, claim.expect_mode, claim.vacuous
        FROM v_assurance_summary AS summary
        LEFT JOIN solve_claims AS claim USING (target_id)
    """).fetchall()
    validate_suite_inventory(suite, [row["name"] for row in results])
    members = suite_members(suite)
    for row in results:
        validate_assurance(row, members[row["name"]])
    for target in TARGETS:
        if target.suite != suite:
            continue
        # The separate supervisor enforces the native ceilings. Check that
        # SQLite recorded the same named inputs and their original bytes.
        report = json.loads((report_root / target.name / "report.json").read_text())
        expected = sorted((case["name"], case["revision"], case["input_sha256"]) for case in report["examples"])
        observed = db.execute("""
            SELECT e.name, e.revision, w.sha256, w.raw_bytes
            FROM fuzz_examples e JOIN targets t USING (target_id)
            JOIN witnesses w USING (witness_id)
            WHERE t.name = ? AND e.outcome = 'passed' AND e.capture_complete AND e.trace_rules_passed
            ORDER BY e.name
        """, (target.declared_name,)).fetchall()
        if any(hashlib.sha256(data).hexdigest() != digest for _, _, digest, data in observed):
            raise LaneFailure(f"{target.name}: suite witness bytes differ from their recorded digest")
        if [row[:3] for row in observed] != expected or len(observed) != db.execute("""
            SELECT count(*) FROM fuzz_examples JOIN targets USING (target_id) WHERE targets.name = ?
        """, (target.declared_name,)).fetchone()[0]:
            raise LaneFailure(f"{target.name}: suite witnesses differ from supervised examples")


def run_suite_report(suite: str, binary: Path, report_root: Path, container: str | None) -> None:
    path = report_root / f"{suite}.sqlite"
    # Solver certification runs independently of the fuzz invocation deadline.
    timeout = 240 if suite == PROOF_SUITE else SMOKE_DEADLINE_SECONDS
    arguments = ["suite", f"--db={path}", f"--timeout={timeout}"]
    if suite == PROOF_SUITE:
        arguments.append("--certify")
    elif suite != MODEL_SUITE:
        # By default Star also profiles every property under the same name.
        # Profiling has a separate command and no role in this verdict.
        arguments.extend(["--only=fuzz", f"--time={SMOKE_SECONDS}"])
    run(invocation(binary, arguments, container), deadline=timeout * len(suite_members(suite)) + 30)
    with contextlib.closing(sqlite3.connect(f"{path.as_uri()}?mode=ro", uri=True)) as db:
        validate_suite_report(db, suite, hashlib.sha256(binary.read_bytes()).hexdigest(), report_root)
    print(f"PASS {suite}: {len(suite_members(suite))} verified targets in {path.name}", flush=True)


def check_assurance_policy() -> None:
    common = {"name": "test", "status": "verified", "trust_level": "full", "evidence_summary": ""}
    claim = {"kind": "solve", "claim_count": 1, "vacuous": 0, "vacuity_ignored_claims": 0}
    evidence = {
        "model": {"kind": "model_explore", "model_extent": "Exhausted", "verify_mode": "EveryStep",
                  "dedup_mode": "Exact", "goals_reached": 2, "goals_total": 2,
                  "total_states": 3, "bounded_reason": None},
        "fuzz": {"kind": "fuzz", "fuzz_accepted": 1, "fuzz_examples_total": 1,
                 "fuzz_goals_reached": 1, "fuzz_goals_total": 1,
                 "fuzz_trace_rules_passed": 1, "fuzz_trace_rules_total": 1},
        "prove": {**claim, "query_kind": "prove", "verdict": "Proved", "certified_claims": 1},
        "find": {**claim, "query_kind": "find", "verdict": "Found", "expect_mode": "Satisfiable"},
    }
    for kind, fields in evidence.items():
        row = {**common, **fields}
        validate_assurance(row, kind)
        for key in ("status", "trust_level", *fields):
            try:
                validate_assurance({**row, key: None if row[key] is not None else "bounded"}, kind)
            except LaneFailure:
                pass
            else:
                raise SystemExit(f"{kind} suite accepted missing or invalid {key}")


def self_test() -> None:
    check_assurance_policy()
    for suite in {*VERIFICATION_MODES, *(target.suite for target in TARGETS)}:
        names = list(suite_members(suite))
        validate_suite_inventory(suite, names)
        for broken in (names[:-1], names + names[:1], names + ["unknown-property"]):
            try:
                validate_suite_inventory(suite, broken)
            except LaneFailure:
                pass
            else:
                raise SystemExit("suite inventory accepted a missing, duplicate or unknown property")
    for suite, suffix in [(MODEL_SUITE, "model explore"), (PROOF_SUITE, "solve")]:
        inventory = [f"{name}\t{suffix}" for name in suite_members(suite)]
        validate_suite_inventory(suite, inventory, listing=True)
        inventory[0] += " unexpected"
        try:
            validate_suite_inventory(suite, inventory, listing=True)
        except LaneFailure:
            pass
        else:
            raise SystemExit("suite accepted the wrong target kind")
    target = TARGETS[0]
    passed = {"format": FORMAT_QUALITY, "metric_version": METRIC_VERSION,
              "target": "roc-pdf-font-inspector-mutation", "host_target": "arm64mac", "profile": PROFILE,
              "command": "run", "outcome": "passed", "baseline_status": "matched",
              "preparation": {"status": "passed"}, "configuration": {"leak_detection": True},
              "examples": [{"name": "valid", "outcome": "passed", "metric_valid": True,
                            "trace_rules_passed": True, "capture_complete": True, "observations": [{"name": "$property"}]}],
              "exploration": {"status": "passed", "accepted": 1}}
    provenance = {"source_revision": "checked-source", "roc_version": "pinned-compiler",
                  "platform_release": PLATFORM_RELEASE, "platform_sha256": PLATFORM_SHA256}
    configuration = {"invocation_deadline_ms": 10000, "campaign_deadline_ms": 16000,
                     "leak_detection": True, "detailed_capture": False, "corpus": "selected-corpus",
                     "exploration_options": ["-runs=64", "-max_len=524288"], "performance_options": []}
    passed["configuration"] = configuration
    baseline = "example-baseline.json"
    passed.update(provenance=provenance, baseline_path=baseline)
    validate = lambda value: validate_report(value, target, "arm64mac", "run", provenance=provenance,
                                            configuration=configuration, baseline=baseline)
    validate(passed)
    validate({**passed, "baseline_status": "improved"})
    mutations = [("baseline_status", "unbaselined"), ("outcome", "baseline_changed"),
                 ("host_target", "x64musl"), ("examples", []),
                 ("exploration", {"status": "passed", "accepted": 0}),
                 ("configuration", {**configuration, "leak_detection": False}),
                 ("configuration", {**configuration, "invocation_deadline_ms": 0}),
                 ("configuration", {**configuration, "exploration_options": ["-runs=999999"]}),
                 ("provenance", {**provenance, "platform_release": "wrong"}),
                 ("provenance", {**provenance, "platform_sha256": "0" * 64}),
                 ("provenance", {**provenance, "source_revision": "unchecked"}),
                 ("provenance", {**provenance, "roc_version": "other-compiler"}),
                 ("baseline_path", "other-baseline.json")]
    for key, value in mutations:
        broken = {**passed, key: value}
        try:
            validate(broken)
        except LaneFailure:
            pass
        else:
            raise SystemExit(f"report self-test failed to reject {key}")
    exceeded_kwargs = {"provenance": provenance, "configuration": configuration, "baseline": baseline,
                       "exceeded": True}
    exceeded_report = {**passed, "outcome": "finding", "baseline_status": "exceeded",
                       "baseline_comparison": {"exceeded": [{"metric": "requested_bytes"}], "changed_examples": []},
                       "exploration": {"status": "skipped", "skipped_reason": "baseline_exceeded",
                                       "attempted": 0, "accepted": 0}}
    validate_report(exceeded_report, target, "arm64mac", "run", **exceeded_kwargs)
    for comparison in ({"exceeded": [], "changed_examples": []},
                       {"exceeded": [{"metric": "requested_bytes"}], "changed_examples": ["valid"]}):
        try:
            validate_report({**exceeded_report, "baseline_comparison": comparison},
                            target, "arm64mac", "run", **exceeded_kwargs)
        except LaneFailure:
            pass
        else:
            raise SystemExit("report self-test accepted a finding beyond the ceiling comparison")
    for key in ("metric_valid", "trace_rules_passed", "capture_complete"):
        broken = copy.deepcopy(passed)
        broken["examples"][0][key] = False
        try:
            validate(broken)
        except LaneFailure:
            pass
        else:
            raise SystemExit(f"report self-test failed to reject {key}")
    stats = {"allocs": 8, "reallocs": 2, "deallocs": 8, "requested_bytes": 200,
             "entry_live_allocs": 0, "entry_live_bytes": 0, "exit_live_allocs": 0,
             "exit_live_bytes": 0, "peak_live_bytes": 100}
    example = {"name": "valid", "revision": "1", "input_sha256": "a" * 64,
               "observations": [{"name": "$property", "complete": True, "stats": stats}]}
    ratchet = {"format": FORMAT_BASELINE, "target": passed["target"], "entries": [
        {key: passed[key] for key in ("host_target", "profile", "metric_version")} | {"examples": [example]}
    ]}
    observed = copy.deepcopy(passed)
    observed["examples"] = [{**passed["examples"][0], **copy.deepcopy(example)}]
    measurements = observed["examples"][0]["observations"][0]["stats"]
    measurements.update(allocs=6, reallocs=3, deallocs=6, requested_bytes=219, peak_live_bytes=110)
    validate_allocation_ratchet(ratchet, observed)
    for key, value in (("reallocs", 5), ("requested_bytes", 221), ("peak_live_bytes", 111), ("exit_live_bytes", 1)):
        broken = copy.deepcopy(observed)
        broken["examples"][0]["observations"][0]["stats"][key] = value
        try:
            validate_allocation_ratchet(ratchet, broken)
        except LaneFailure:
            pass
        else:
            raise SystemExit(f"ratchet self-test accepted a regression in {key}")
    altered = copy.deepcopy(observed)
    altered["examples"][0]["input_sha256"] = "b" * 64
    try:
        validate_allocation_ratchet(ratchet, altered)
    except LaneFailure:
        pass
    else:
        raise SystemExit("ratchet self-test accepted a different named input")
    validate_platform_header('app [target] { star: platform "' + PLATFORM_SOURCE + '" }')
    for source in ('app [target] { star: platform "other" }',
                   '# star: platform "' + PLATFORM_SOURCE + '"\napp [target] { star: platform "other" }',
                   'app [target] { fuzz: platform "' + PLATFORM_SOURCE + '" }',
                   'app [target] {}'):
        try:
            validate_platform_header(source)
        except LaneFailure:
            pass
        else:
            raise SystemExit("platform binding self-test accepted an unverified header")
    build = {"source_sha256": "source", "compiler": "compiler", "target": "arm64mac",
             "platform_sha256": PLATFORM_SHA256, "profile": PROFILE,
             "build_flags": list(BUILD_FLAGS)}
    recorded = {**build, "binary_sha256": "binary"}
    validate_build_identity(recorded, build, "binary")
    for key in (*build, "binary_sha256"):
        broken = {**recorded, key: "different"}
        try:
            validate_build_identity(broken, build, "binary")
        except LaneFailure:
            pass
        else:
            raise SystemExit(f"build identity self-test failed to reject {key}")
    for legacy in ({key: value for key, value in recorded.items() if key != "build_flags"},
                   {**recorded, "build_flags": ["--fuzz"]}):
        try:
            validate_build_identity(legacy, build, "binary")
        except LaneFailure:
            pass
        else:
            raise SystemExit("build identity accepted a legacy cache-enabled executable")
    print("PASS fuzz report/build identity policy self-test", flush=True)


def default_build_jobs() -> int:
    """Parallel `roc build --fuzz` processes the machine's memory allows.

    An LLVM fuzz build of a facade target peaks at about 5.6 GB resident on
    nightly-2026-10-23, so each build is budgeted 6 GB with 2 GB held back.
    """
    cpus = max(1, os.cpu_count() or 1)
    try:
        memory = os.sysconf("SC_PAGE_SIZE") * os.sysconf("SC_PHYS_PAGES")
    except (OSError, ValueError):
        return 1
    cgroup_limit = Path("/sys/fs/cgroup/memory.max")
    try:
        value = cgroup_limit.read_text(encoding="ascii").strip()
        if value != "max":
            memory = min(memory, int(value))
    except (OSError, ValueError):
        pass
    by_memory = max(1, (memory - 2 * 1024**3) // (6 * 1024**3))
    return max(1, min(cpus, by_memory))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument(
        "--mode",
        choices=("smoke", "campaign"),
        default="smoke",
        help="smoke: replay seeds plus a few fixed-seed inputs within one second per target (default); "
        f"campaign: a bounded search of --runs inputs per target (default {CAMPAIGN_RUNS})",
    )
    campaign_budget = parser.add_mutually_exclusive_group()
    campaign_budget.add_argument("--runs", type=int, help="campaign executions per target")
    campaign_budget.add_argument("--seconds-per-target", type=int, help="campaign search time per target in seconds")
    parser.add_argument("--self-test", action="store_true", help="check report rejection policy without compiling targets")
    parser.add_argument("--no-build", action="store_true", help="reuse only an executable whose source/compiler stamp still matches")
    parser.add_argument("--linux-x64-container", metavar="IMAGE", help="cross-build x64musl and execute in the named Linux container")
    operation = parser.add_mutually_exclusive_group()
    operation.add_argument("--verification-only", action="store_true", help="run only the deterministic model and solver suite")
    operation.add_argument("--check-only", action="store_true", help="check declared examples/baselines without exploration")
    operation.add_argument("--accept-baselines", action="store_true", help="explicit maintainer acceptance of reviewed named-example observations")
    parser.add_argument(
        "--targets",
        action="append",
        metavar="NAME",
        help="run only this target; repeatable",
    )
    parser.add_argument(
        "--jobs",
        type=int,
        help="parallel target builds (default: as many as memory allows at 6 GB each); runs stay sequential",
    )
    parser.add_argument("--timeout", type=int, default=10, help="seconds per target call")
    parser.add_argument("--memory-limit", type=int, default=2048, help="MB per target process")
    args = parser.parse_args()
    self_test()
    if args.self_test:
        return
    if args.timeout < 1 or args.memory_limit < 1:
        parser.error("--timeout and --memory-limit must be positive")
    host = host_target(args.linux_x64_container)
    compiler = compiler_version()
    revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    if subprocess.check_output(["git", "status", "--porcelain"], cwd=ROOT, text=True).strip():
        revision += "-dirty"
    command = "accept" if args.accept_baselines else "check" if args.check_only else "run"
    BASELINES.mkdir(exist_ok=True)
    report_root = ARTIFACTS / f"{host}-{command}-{datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S')}-{os.getpid()}"
    report_root.mkdir(parents=True)
    print(f"Supervisor evidence: {report_root.relative_to(ROOT)}", flush=True)

    known = {target.name: target for target in TARGETS}
    if args.verification_only:
        if args.targets or args.mode != "smoke":
            parser.error("--verification-only cannot select fuzz targets or a campaign")
        selected = []
    elif args.targets:
        unknown = sorted(set(args.targets) - set(known))
        if unknown:
            raise SystemExit(f"unknown targets: {', '.join(unknown)}")
        selected = [known[name] for name in dict.fromkeys(args.targets)]
    else:
        selected = list(TARGETS)

    if args.mode == "smoke":
        if args.runs is not None or args.seconds_per_target is not None:
            parser.error("--runs and --seconds-per-target apply to --mode campaign")
        budget = Budget(SMOKE_RUNS, SMOKE_SECONDS, SMOKE_SEED, SMOKE_DEADLINE_SECONDS)
    elif args.seconds_per_target is not None:
        if args.seconds_per_target < 1:
            parser.error("--seconds-per-target must be positive")
        budget = Budget(None, args.seconds_per_target, None, args.seconds_per_target + args.timeout + 60)
    else:
        runs = CAMPAIGN_RUNS if args.runs is None else args.runs
        if runs < 1:
            raise SystemExit("--runs must be positive")
        budget = Budget(runs, None, None, CAMPAIGN_DEADLINE_SECONDS)

    WORK.mkdir(parents=True, exist_ok=True)
    SEEDS.mkdir(parents=True, exist_ok=True)
    jobs = default_build_jobs() if args.jobs is None else args.jobs
    if jobs < 1:
        raise SystemExit("--jobs must be positive")
    suites = list(dict.fromkeys(target.suite for target in selected))
    check_suites = command == "run" and args.mode == "smoke" and not args.targets
    if check_suites:
        suites.extend(VERIFICATION_MODES)
    total = len(selected) + (len(MODELS) + len(PROOFS) + len(WITNESSES) if check_suites else 0)
    print(f"Checking {total} targets across {len(suites)} suites", flush=True)
    (report_root / "invocation.json").write_text(json.dumps({
        "format": "roc-pdf-fuzz-lane/1", "source_revision": revision, "compiler": compiler,
        "platform_release": PLATFORM_RELEASE, "platform_sha256": PLATFORM_SHA256, "profile": PROFILE,
        "host_target": host, "command": command, "mode": args.mode,
        "runs": budget.runs, "seconds": budget.seconds, "seed": budget.seed,
        "hard_deadline_seconds": budget.deadline, "timeout_seconds": args.timeout,
        "suite_reports": suites if check_suites else [],
        "memory_limit_mb": args.memory_limit, "targets": [target.name for target in selected],
    }, indent=2) + "\n")
    failures: list[str] = []
    binaries: dict[str, Path] = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as executor:
        futures = {executor.submit(build_suite, suite, host, compiler, args.no_build, log_dir=report_root): suite
                   for suite in suites}
        for future in concurrent.futures.as_completed(futures):
            suite = futures[future]
            try:
                binary = future.result()
                inventory = subprocess.check_output(
                    invocation(binary, ["--list-targets"], args.linux_x64_container),
                    text=True, timeout=30,
                ).splitlines()
                validate_suite_inventory(suite, inventory, listing=True)
                binaries[suite] = binary
            except (LaneFailure, subprocess.SubprocessError, OSError) as error:
                print(f"FAIL {suite}: build or inventory {error}", flush=True)
                failures.extend(member.name for member in selected if member.suite == suite)
                if suite in VERIFICATION_MODES:
                    failures.append(suite)
    # Keep native measurements sequential, with a separate corpus for each target.
    for target in selected:
        if target.suite not in binaries:
            continue
        try:
            elapsed = fuzz_target(target, binaries[target.suite], budget, args.timeout, args.memory_limit,
                                  host=host, container=args.linux_x64_container, command=command,
                                  report_root=report_root, compiler=compiler, revision=revision)
        except (LaneFailure, subprocess.SubprocessError, OSError) as error:
            print(f"FAIL {target.name}: {error}", flush=True)
            failures.append(target.name)
        else:
            print(f"PASS {target.name} ({command}, {args.mode}, workload {elapsed:.1f}s)", flush=True)
    if check_suites:
        for suite, binary in binaries.items():
            try:
                run_suite_report(suite, binary, report_root, args.linux_x64_container)
            except (LaneFailure, sqlite3.Error, subprocess.SubprocessError, OSError, ValueError, KeyError) as error:
                print(f"FAIL {suite}: {error}", flush=True)
                failures.append(suite)
    (report_root / "lane-summary.json").write_text(json.dumps({"failed_targets": failures,
        "passed_targets": [target.name for target in selected if target.name not in failures]}, indent=2) + "\n")
    if failures:
        raise SystemExit(
            f"fuzz {args.mode} failed for {', '.join(failures)}; inputs are under {ARTIFACTS.relative_to(ROOT)}/"
        )
    print(f"PASS fuzz {args.mode} ({total} targets)", flush=True)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(130)
