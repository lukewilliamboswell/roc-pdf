#!/usr/bin/env python3
"""Build `fuzz/allocation_profile.roc` and tabulate per-stage Roc allocations.

Use these counts to diagnose changes to a stage or kernel. Run
`scripts/test.py` to check the fixture baselines.

Each workload is replayed as its own input (the selector byte), so one
workload's allocations never include another's. The run is saved as JSON and
compared against the previous saved run, or against `--compare FILE`:

```sh
./scripts/profile.py                 # build, measure, diff against last run
./scripts/profile.py --save baseline # also keep a named snapshot
./scripts/profile.py --compare .roc-pdf-tmp/profile/baseline.json
```

Builds use the dev backend and the compiler cache; pass `--no-cache` to rule
the cache out when a count looks surprising.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

import fuzz as fuzz_lane

ROOT = Path(__file__).resolve().parents[1]
ROC = os.environ.get("ROC", "roc")
WORK = ROOT / ".roc-pdf-tmp" / "profile"
SOURCE = ROOT / "fuzz" / "allocation_profile.roc"
# Selector order: the documents of fuzz/ProfileWorkloads.roc, then the
# kernels of fuzz/ProfileKernels.roc.
WORKLOADS = (
    "report",
    "report_x10",
    "builtin_paragraphs",
    "builtin_paragraphs_x10",
    "deflate_icc",
    "deflate_content",
    "sha256_content",
    "register_inter",
    "deflate_content_fastest",
    "deflate_content_smallest",
)
LINE = re.compile(r'PROFILE (\S+) (\S+) (\d+)')


def build(binary: Path, opt: str, cache: bool, host: str) -> None:
    command = [ROC, "build", f"--opt={opt}", "--specialize=yes", f"--target={host}", str(SOURCE.relative_to(ROOT)), f"--output={binary}"]
    if not cache:
        command.append("--no-cache")
    try:
        fuzz_lane.run(command)
    except fuzz_lane.LaneFailure as error:
        raise SystemExit(f"Profiler build {error}") from error
    if not binary.is_file():
        raise SystemExit("Profiler build produced no executable")


def measure(binary: Path, report_root: Path, container: str | None, *, smoke: bool) -> dict[str, dict[str, int]]:
    results: dict[str, dict[str, int]] = {}
    for index, name in enumerate(WORKLOADS):
        if smoke and name not in ("report", "deflate_icc"):
            continue
        selector = report_root / f"select-{index}"
        selector.write_bytes(bytes([index]))
        report_dir = report_root / name
        command = fuzz_lane.invocation(binary, ["measure", str(selector), f"--report-dir={report_dir}"], container)
        result = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, timeout=60)
        if result.returncode != 0:
            sys.stdout.write(result.stdout + result.stderr)
            raise SystemExit(f"{name}: supervised measurement failed ({result.returncode})")
        report = json.loads((report_dir / "report.json").read_text())
        expected = {"format": fuzz_lane.FORMAT_QUALITY, "metric_version": fuzz_lane.METRIC_VERSION,
                    "target": "roc-pdf-allocation-profile", "host_target": fuzz_lane.host_target(container),
                    "command": "measure", "outcome": "passed"}
        examples = report.get("examples", [])
        if (any(report.get(key) != value for key, value in expected.items()) or len(examples) != 1
                or report.get("configuration", {}).get("leak_detection") is not True):
            raise SystemExit(f"{name}: incomplete or failed supervisor report")
        example = examples[0]
        observations = example["observations"]
        if (example["input_sha256"] != hashlib.sha256(selector.read_bytes()).hexdigest()
                or example["outcome"] != "passed" or not example["metric_valid"] or not example["capture_complete"]
                or not example["trace_rules_passed"] or not all(region["complete"] for region in observations)
                or observations != json.loads(result.stdout)):
            raise SystemExit(f"{name}: missing or inconsistent replay observations")
        named = {region["name"]: region["stats"]["allocs"] + region["stats"]["reallocs"]
                 for region in observations if region["name"] != "$property"}
        if len(named) + 1 != len(observations) or observations[0]["name"] != "$property":
            raise SystemExit(f"{name}: missing root or duplicate allocation region")
        if index < 4:
            expected = {"fonts", "author", "prepare", "emit"}
            if set(named) != expected:
                raise SystemExit(f"{name}: expected named phase observations, got {sorted(named)}")
            stages = {**named, "total": sum(named.values())}
        else:
            if set(named) != {name}:
                raise SystemExit(f"{name}: missing named kernel observation")
            stages = {"total": named[name]}
        # The debug protocol supplies output metadata only. Allocation evidence
        # comes directly from the supervisor's typed named observations.
        metadata = (report_dir / "run.log").read_text()
        stages.update({stage: int(value) for workload, stage, value in LINE.findall(metadata)
                       if workload == name and stage in {"pdf_bytes", "pdf_fnv", "output"}})
        if index < 4:
            if stages.get("pdf_bytes", 0) == 0 or "pdf_fnv" not in stages:
                raise SystemExit(f"{name}: missing PDF output metadata")
        elif "output" not in stages:
            raise SystemExit(f"{name}: missing kernel output metadata")
        results[name] = stages
    return results


def table(current: dict[str, dict[str, int]], previous: dict[str, dict[str, int]] | None) -> str:
    stages = ("fonts", "prepare", "emit", "total", "pdf_bytes")
    changed = [
        name
        for name, values in current.items()
        if "pdf_fnv" in values and (previous or {}).get(name, {}).get("pdf_fnv") not in (None, values["pdf_fnv"])
    ]
    lines = [f"{'workload':<24}" + "".join(f"{stage:>22}" for stage in stages)]
    for name, values in current.items():
        cells = []
        for stage in stages:
            value = values.get(stage, 0)
            before = (previous or {}).get(name, {}).get(stage)
            if before is None or before == value:
                cells.append(f"{value:>22}")
            else:
                change = (value - before) * 100 / before if before else 0.0
                cells.append(f"{f'{value} ({change:+.1f}%)':>22}")
        lines.append(f"{name:<24}" + "".join(cells))
    if changed:
        lines.append(f"PDF BYTES CHANGED: {', '.join(changed)}")
    return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--opt", default="dev", choices=("dev", "speed", "size"))
    parser.add_argument("--linux-x64-container", metavar="IMAGE", help="cross-build and measure the Linux x64musl profile")
    parser.add_argument("--no-cache", action="store_true", help="build without the compiler cache")
    parser.add_argument("--no-build", action="store_true", help="measure the existing binary")
    parser.add_argument("--compare", type=Path, help="compare against this saved run instead of the last one")
    parser.add_argument("--save", metavar="NAME", help="also save this run as .roc-pdf-tmp/profile/NAME.json")
    parser.add_argument("--smoke", action="store_true", help="check one document and one kernel without updating profile history")
    args = parser.parse_args()
    if args.smoke and (args.compare or args.save):
        parser.error("--smoke does not compare or save profile history")

    WORK.mkdir(parents=True, exist_ok=True)
    try:
        fuzz_lane.validate_platform_header(SOURCE.read_text())
    except fuzz_lane.LaneFailure as error:
        raise SystemExit(f"Profiler {error}") from error
    host = fuzz_lane.host_target(args.linux_x64_container)
    binary = WORK / f"allocation_profile-{host}-{args.opt}-roc-star-{fuzz_lane.PLATFORM_RELEASE}"
    stamp = binary.with_name(binary.name + ".build.json")
    compiler = fuzz_lane.compiler_version()
    build_identity = {"source_sha256": fuzz_lane.source_digest("allocation_profile"), "compiler": compiler,
                      "target": host, "platform_sha256": fuzz_lane.PLATFORM_SHA256, "profile": args.opt,
                      "specialization": "yes"}
    if not args.no_build:
        build_identity["cache"] = not args.no_cache
        build(binary, args.opt, not args.no_cache, host)
        if fuzz_lane.source_digest("allocation_profile") != build_identity["source_sha256"]:
            raise SystemExit("Profiler source changed during compilation; rebuild before measuring")
        stamp.write_text(json.dumps({**build_identity, "binary_sha256": hashlib.sha256(binary.read_bytes()).hexdigest()}, indent=2) + "\n")
    if not binary.is_file() or not stamp.is_file():
        raise SystemExit("--no-build requires a prior recorded profiler build")
    recorded_build = json.loads(stamp.read_text())
    if args.no_build:
        if type(recorded_build.get("cache")) is not bool:
            raise SystemExit("Profiler build is missing its cache policy. Rebuild before measuring.")
        build_identity["cache"] = False if args.no_cache else recorded_build["cache"]
    try:
        fuzz_lane.validate_build_identity(recorded_build, build_identity, hashlib.sha256(binary.read_bytes()).hexdigest())
    except fuzz_lane.LaneFailure as error:
        raise SystemExit(f"Profiler {error}") from error
    report_root = WORK / f"measure-{host}-{datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S')}-{os.getpid()}"
    report_root.mkdir()
    current = measure(binary, report_root, args.linux_x64_container, smoke=args.smoke)
    if args.smoke:
        if set(current) != {"report", "deflate_icc"}:
            raise SystemExit("Profile smoke requires both the report and ICC compression")
        print(f"Verified document and kernel observations in {report_root}")
        return
    identity = {"format": "roc-pdf-profile/1", "metric_version": fuzz_lane.METRIC_VERSION,
                "platform_release": fuzz_lane.PLATFORM_RELEASE, "platform_sha256": fuzz_lane.PLATFORM_SHA256,
                "allocation_count": "roc_alloc+roc_realloc",
                "compiler": recorded_build["compiler"], "host": host, "backend": args.opt,
                "specialization": "yes"}
    record = {**identity, "build": recorded_build, "workloads": current}
    last = WORK / f"last-{host}-{args.opt}-roc-star-{fuzz_lane.PLATFORM_RELEASE}.json"
    reference = args.compare or last
    previous_record = json.loads(reference.read_text()) if reference.is_file() else None
    if previous_record is not None and {k: previous_record.get(k) for k in identity} != identity:
        raise SystemExit("Profile instrumentation identity differs; keep the old evidence and make a fresh profile reference")
    previous = previous_record["workloads"] if previous_record is not None else None
    print(table(current, previous))
    if previous is not None:
        print(f"(compared with {reference.relative_to(ROOT) if reference.is_relative_to(ROOT) else reference})")
    last.write_text(json.dumps(record, indent=1, sort_keys=True) + "\n")
    if args.save:
        (WORK / f"{args.save}.json").write_text(json.dumps(record, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
