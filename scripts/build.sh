#!/usr/bin/env bash
# Build plugins/<name>/plugin.wasm, or every plugin when no name is given.
#   scripts/build.sh [plugin]
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"
[ $# -le 1 ] || die "usage: scripts/build.sh [plugin]"
load_toolchain

if [ $# -eq 1 ]; then
  names="$1"
else
  names="$(all_plugins)"
fi
[ -n "$names" ] || die "no plugin to build"

while read -r name; do
  require_plugin "$name"
  out="$REPO/plugins/$name/plugin.wasm"
  # Remove the old module first, so a failed build cannot pass for a new one.
  rm -f "$out"
  bash "$SWITCHBLADE/scripts/build-plugin.sh" "$REPO/plugins/$name" -o "$out" </dev/null
  [ -s "$out" ] || die "the build of $name wrote no module"
  echo "build.sh: $name ($(wc -c <"$out" | tr -d ' ') bytes)"
done <<<"$names"
