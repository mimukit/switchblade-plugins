#!/usr/bin/env bash
# The done-gate: pure tests, the build, and the whole-plugin tests of every plugin.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"
[ $# -eq 0 ] || die "usage: scripts/test.sh"
load_toolchain

"$REPO/scripts/build.sh"

# The tests need the repo's code and Switchblade's host in one Blood workspace. Stage copies, so the
# toolchain stays clean. The compiler cache stays in place between runs.
STAGE="$REPO/.build/test"
mkdir -p "$STAGE"
rm -rf "$STAGE/libs" "$STAGE/plugins" "$STAGE/tests"
mkdir -p "$STAGE/libs"
cp -R "$SWITCHBLADE"/libs/{bwasm,plugin,plugin-host} "$STAGE/libs/"
cp "$REPO"/tests/host-shim/*.blood "$STAGE/libs/plugin-host/"
cp -R "$REPO/plugins" "$REPO/tests" "$STAGE/"
rm -rf "$STAGE/tests/host-shim"
cat >"$STAGE/workspace.blood" <<'WORKSPACE'
Workspace {
    members: ["libs/*", "plugins/*", "tests/*"]
}
WORKSPACE

files=()
while read -r file; do
  files+=("$file")
done < <(cd "$STAGE" && find plugins tests -name '*_tests.blood' -type f | sort)
[ ${#files[@]} -gt 0 ] || die "no tests found"

# The whole-plugin tests read plugin.wasm at run time, so a cached verdict can be wrong.
cd "$STAGE"
BLOOD_NO_VERDICT_CACHE=1 "$BLOOD" --db "$STAGE/.blood/store" --format=tty test --release --timeout 120 "${files[@]}"
echo "test.sh: passed"
