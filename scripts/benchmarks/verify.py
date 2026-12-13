"""Check the workload inventory and deterministic evidence in a Star bench report."""

import argparse
import hashlib
import json
import platform
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REFERENCE = ROOT / "benchmarks/allocations.json"


def provenance():
    # Include embedded inputs and immutable dependency URLs. These hashes
    # identify a measurement without blocking comparisons across source edits.
    digest = hashlib.sha256()
    sources = [
        ROOT / "benchmarks/workloads.roc",
        ROOT / "benchmarks/Documents.roc",
        ROOT / "examples/business-report/drying-yard.jpg",
        ROOT / "examples/ordered-han/fonts/ReceivingHan-Regular.ttf",
        *sorted((ROOT / "package").rglob("*")),
    ]
    for path in sources:
        if path.is_file():
            digest.update(path.relative_to(ROOT).as_posix().encode() + b"\0")
            digest.update(hashlib.sha256(path.read_bytes()).digest())
    return {
        "roc": (ROOT / ".roc-version").read_text().strip(),
        "host": f"{platform.machine()}-{platform.system().lower()}",
        "mode": "speed --debug",
        "source_sha256": digest.hexdigest(),
    }


def observations(report, *, smoke):
    if report["schema"] != "roc-star-bench/0" or report["instrumented"] or not report["debug_info"]:
        raise ValueError("Expected a plain --debug Star benchmark report")
    workloads = {}
    for workload in report["workloads"]:
        name = workload["name"]
        if name in workloads or workload["kind"] != "workload":
            raise ValueError(f"Unexpected or duplicate workload {name}")
        growth = workload["max_growth"]
        if growth["declared"] not in ("Linear", "NLogN") or growth["over"]:
            raise ValueError(f"{name}: missing or exceeded growth limit {growth}")
        if not smoke and not growth["judged"]:
            print(f"{name}: {growth['note']}. Checking allocation growth independently.")
        cases = []
        for case in workload["cases"]:
            units = case["size"]
            label = f"{name} at {units}"
            if case["failed"] is not None or case["runs"] < 1 or case["warmup_runs"] < 1:
                raise ValueError(f"{label}: incomplete benchmark {case['failed']}")
            sizes = case["sizes"]
            if sizes["units"] != units or case["x"] != units or not sizes["work"]:
                raise ValueError(f"{label}: missing or mismatched result {sizes}")
            row = {"units": units, "work": sizes["work"]}
            if not smoke:
                for metric in ("allocs", "alloc_bytes"):
                    values = case["metrics"][metric]["values"]
                    if (len(values) != case["runs"] or len(set(values)) != 1
                            or any(type(n) is not int or n <= 0 for n in values)):
                        raise ValueError(f"{label}: inconsistent {metric} {values}")
                    row[metric] = values[0]
            cases.append(row)
        sizes = [case["units"] for case in cases]
        if smoke:
            if sizes != [2]:
                raise ValueError(f"{name}: expected smoke size 2, got {sizes}")
        elif len(sizes) < 3 or sizes != sorted(set(sizes)) or sizes[0] <= 1 or sizes[-1] < 4 * sizes[0]:
            raise ValueError(f"{name}: insufficient distinct scales {sizes}")
        workloads[name] = {"growth": growth["declared"], "cases": cases}
    if not workloads:
        raise ValueError("No workloads ran")
    return workloads


def check_costs(name, workload, expected):
    cases = workload["cases"]
    reference = expected["cases"]
    if [c["units"] for c in cases] != [c["units"] for c in reference]:
        raise ValueError(f"{name}: case sizes changed")
    for case, bound in zip(cases, reference):
        label = f"{name} at {case['units']}"
        if case["work"] != bound["work"]:
            raise ValueError(f"{label}: work changed from {bound['work']} to {case['work']}")
        if case["allocs"] > bound["allocs"]:
            raise ValueError(f"{label}: {case['allocs']} allocation events exceed {bound['allocs']}")
        if 10 * case["alloc_bytes"] > 11 * bound["alloc_bytes"]:
            raise ValueError(f"{label}: {case['alloc_bytes']} bytes exceed 110% of {bound['alloc_bytes']}")
        if case["allocs"] < bound["allocs"] or case["alloc_bytes"] < bound["alloc_bytes"]:
            print(f"{label}: review lower cost {case}")

    # Check the endpoints even if timing is noisy or the PMU is unavailable.
    def scale(units):
        return units if workload["growth"] == "Linear" else units * (units - 1).bit_length()

    first, last = cases[0], cases[-1]
    for metric in ("allocs", "alloc_bytes"):
        if 10 * last[metric] * scale(first["units"]) > 11 * first[metric] * scale(last["units"]):
            raise ValueError(f"{name}: {metric} grew faster than {workload['growth']} with 10% headroom")


def verify(actual, expected, *, smoke):
    if actual.keys() != expected.keys():
        raise ValueError(f"Workload inventory changed: {sorted(actual.keys() ^ expected.keys())}")
    for name, workload in actual.items():
        if workload["growth"] != expected[name]["growth"]:
            raise ValueError(f"{name}: growth limit changed")
        if not smoke:
            check_costs(name, workload, expected[name])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=("smoke", "check"))
    parser.add_argument("report", type=Path)
    args = parser.parse_args()
    smoke = args.mode == "smoke"
    actual = observations(json.loads(args.report.read_text()), smoke=smoke)
    if not smoke:
        candidate = args.report.with_name("candidate.json")
        build = provenance()
        candidate.write_text(json.dumps({"build": build, "workloads": actual}, indent=2) + "\n")
        print(f"Review measurements in {candidate}")
    reference = json.loads(REFERENCE.read_text())
    if not smoke:
        baseline = reference["build"]
        if (build["roc"], build["mode"]) != (baseline["roc"], baseline["mode"]):
            raise ValueError(f"Recheck compiler and backend before comparing {build} to {baseline}")
        print(f"Comparing {build['host']} against {baseline['host']} ceilings")
    verify(actual, reference["workloads"], smoke=smoke)
    print(f"Verified {len(actual)} workloads and {sum(len(w['cases']) for w in actual.values())} cases")


if __name__ == "__main__":
    main()
