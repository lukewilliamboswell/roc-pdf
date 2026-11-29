#!/usr/bin/env bash
set -euo pipefail

roc="${ROC:-roc}"
pin="$(cat .roc-version)"
version="$("$roc" version)"
if [[ "$version" != "Roc compiler version $pin" ]]; then
    echo "Expected Roc $pin, got $version" >&2
    exit 1
fi

mkdir -p .roc-pdf-tmp/bench
work="$(mktemp -d .roc-pdf-tmp/bench/smoke.XXXXXX)"
"$roc" build --opt=speed --debug --no-cache benchmarks/workloads.roc --output="$work/workloads"
"$work/workloads" bench --sizes=2 --time=0.1 --min-time=0 --min-runs=1 --max-runs=1 \
    --no-cpu --no-allocs --fail-on=none --timeout=10 --memory-limit=2048 --output="$work/report"
