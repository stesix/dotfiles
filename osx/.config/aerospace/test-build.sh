#!/usr/bin/env bash
set -euo pipefail

source_dir=$(cd -- "$(dirname -- "$0")" && pwd)
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT
mkdir "$test_dir/config" "$test_dir/bin"
cp "$source_dir/build.sh" "$test_dir/config/build.sh"
printf 'start-at-login = true\n' >"$test_dir/config/00__main.toml"
printf '#!/bin/sh\nexit 0\n' >"$test_dir/bin/aerospace"
chmod +x "$test_dir/bin/aerospace"
export PATH="$test_dir/bin:$PATH"

# Build from another directory, then check an unchanged build.
cd "$test_dir"
bash config/build.sh | grep -q 'Changes found'
grep -q 'start-at-login = true' config/aerospace.toml
bash config/build.sh | grep -q 'No changes found'
cp config/aerospace.toml expected.toml

# A failed generation must leave the active config intact and clean up.
printf '#!/bin/sh\nexit 1\n' >bin/cat
chmod +x bin/cat
if bash config/build.sh; then
    echo 'Expected generation to fail' >&2
    exit 1
fi
cmp expected.toml config/aerospace.toml
shopt -s nullglob
leftovers=(config/aerospace.toml.*)
[[ ${#leftovers[@]} -eq 0 ]]
printf 'Build checks passed\n'
