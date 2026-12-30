#!/usr/bin/env bash
# Build one plugin and install it into Switchblade on this machine.
#   scripts/install.sh <plugin>
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"
[ $# -eq 1 ] || die "usage: scripts/install.sh <plugin>"
require_plugin "$1"

cli="$(command -v switchblade || true)"
[ -n "$cli" ] || cli="/Applications/Switchblade.app/Contents/MacOS/switchblade"
[ -x "$cli" ] || die "the switchblade command is missing. Install Switchblade first."

"$REPO/scripts/build.sh" "$1"
"$cli" ext install "$REPO/plugins/$1" --yes
