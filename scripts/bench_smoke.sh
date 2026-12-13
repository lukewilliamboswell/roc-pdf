#!/usr/bin/env bash
set -euo pipefail

roc="${ROC:-roc}"
pin="$(cat .roc-version)"
version="$("$roc" version)"
if [[ "$version" != "Roc compiler version $pin" ]]; then
    echo "Expected Roc $pin, got $version" >&2
    exit 1
fi

case "$*" in
    "")
        # One execution check per workload, without a performance verdict.
        python3 -m unittest discover -s scripts/benchmarks
        mode=smoke
        opt=dev
        limits=(--sizes=2 --time=0.1 --min-time=0 --min-runs=1 --max-runs=1 --timeout=10)
        ;;
    --check)
        mode=check
        opt=speed
        limits=(--time=0.5 --min-time=0.05 --min-runs=3 --max-runs=5 --timeout=90)
        ;;
    *)
        echo "usage: $0 [--check]" >&2
        exit 2
        ;;
esac

mkdir -p .roc-pdf-tmp/bench
work="$(mktemp -d ".roc-pdf-tmp/bench/$mode.XXXXXX")"
echo "Running $mode with Roc $pin --opt=$opt --debug in $work"
"$roc" build --opt="$opt" --debug --no-cache benchmarks/workloads.roc --output="$work/workloads"
# Disable stack sampling. Star still counts each allocation and reallocation.
"$work/workloads" bench "${limits[@]}" --no-cpu --no-allocs --memory-limit=2048 --output="$work/report"
python3 scripts/benchmarks/verify.py "$mode" "$work/report/bench.json"

if [[ "$mode" == smoke ]]; then
    python3 scripts/benchmarks/smoke_apps.py "$roc" "$work"
    python3 scripts/profile.py --smoke
fi
