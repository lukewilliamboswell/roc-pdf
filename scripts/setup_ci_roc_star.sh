#!/usr/bin/env bash
set -euo pipefail

# This is a source checkout until roc-star publishes the migrated platform.
revision=a5b278b8f9201bf4491fb35f51d6126db1e3083f
repository=https://github.com/lukewilliamboswell/roc-star.git
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
checkout="$(dirname -- "$root")/roc-fuzz"
zig=$(command -v zig-roc-star)

mkdir -- "$checkout"
git -C "$checkout" init --quiet
git -C "$checkout" fetch --quiet --depth=1 "$repository" "$revision"
git -C "$checkout" checkout --quiet --detach FETCH_HEAD
test "$(git -C "$checkout" rev-parse HEAD)" = "$revision"
printf 'Building roc-star source %s\n' "$revision"

cd -- "$checkout"
# The source recipe verifies libFuzzer against the upstream source pin.
roc scripts/build_platform.roc --zig "$zig" --libraries source
