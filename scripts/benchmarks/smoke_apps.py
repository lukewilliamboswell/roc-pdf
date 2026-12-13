"""Run each standalone benchmark once and compare its output with the same Star run."""

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

from verify import ROOT, observations

# Match the inputs in benchmarks/workloads.roc, including the two chunk policies.
APPS = {
    "drawing_authoring": ("drawing authoring", []),
    "flow": ("flow", ["--delivery", "own"]),
    "furniture": ("running header", []),
    "graphics": ("distinct rasters", ["--rasters", "2"]),
    "jpeg": ("jpeg share chunks", ["--delivery", "share"]),
    "mixed_script": ("mixed script paragraph", []),
    "scoped_wrapper": ("inherited scopes", ["--scope-depth", "12"]),
    "source": ("source block", ["--highlight"]),
    "stress": ("maintenance report", ["--generated-contents", "--index-targets-per-term", "4"]),
    "style": ("styled paragraph", []),
    "wide_table": ("wide table", []),
}


def check_pdf(path, work):
    data = path.read_bytes()
    _, _, length, fingerprint = work.split("/")
    # FNV-1a over all bytes, as in the Star workload's output check.
    value = 14695981039346656037
    for byte in data:
        value = (value ^ byte) * 1099511628211 % (1 << 64)
    if (len(data), value) != (int(length), int(fingerprint)):
        raise ValueError(f"{path}: PDF differs from the corresponding Star workload")
    return len(data)


def smoke_apps(roc, work):
    sources = {
        path.stem: path
        for path in (ROOT / "benchmarks").glob("*.roc")
        if path.name != "workloads.roc" and re.search(r"^app\s", path.read_text(), re.MULTILINE)
    }
    if sources.keys() != APPS.keys():
        raise ValueError(f"Update smoke cases for {sorted(sources.keys() ^ APPS.keys())}")
    report = json.loads((work / "report/bench.json").read_text())
    workloads = observations(report, smoke=True)
    for name, (target, options) in APPS.items():
        case, = workloads[target]["cases"]
        units = str(case["units"])
        pdf = work / f"{name}.pdf"
        args = ["--depth", units] if name == "drawing_authoring" else ["--units", units, "--output", pdf]
        with tempfile.TemporaryDirectory(dir=work) as build:
            binary = Path(build) / name
            subprocess.run([roc, "build", "--opt=dev", sources[name], f"--output={binary}"], check=True)
            output = subprocess.check_output([binary, "--iterations", "1", *args, *options], text=True, timeout=1)
        if name == "drawing_authoring":
            expected = f"Drawing command count: {case['work']}"
        else:
            length = check_pdf(pdf, case["work"])
            expected = f"pdf-{name.replace('_', '-')}-bench: phase=full units={units} iterations=1 output_bytes={length}"
        if output.strip() != expected:
            raise ValueError(f"{name}: expected {expected!r}, got {output!r}")
        print(output.strip(), flush=True)


if __name__ == "__main__":
    smoke_apps(sys.argv[1], Path(sys.argv[2]))
