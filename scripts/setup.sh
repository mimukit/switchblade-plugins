#!/usr/bin/env bash
# Get the pinned Switchblade source and its Blood compiler into .toolchain/.
# It is safe to run again, and it does nothing when both are in place.
# It never runs Switchblade's bootstrap.sh, which can change the login Keychain.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

URL="https://github.com/anomalyco/switchblade.git"
REF="$(cat "$REPO/SWITCHBLADE_REF")"
[[ "$REF" =~ ^[0-9a-f]{40}$ ]] || die "SWITCHBLADE_REF must hold one full commit hash"

command -v wasm-ld >/dev/null || die "wasm-ld is missing. Install it with: brew install lld"

if [ ! -d "$SWITCHBLADE/.git" ]; then
  git init --quiet "$SWITCHBLADE"
fi
if [ "$(git -C "$SWITCHBLADE" rev-parse --verify --quiet HEAD || true)" != "$REF" ]; then
  echo "setup.sh: fetching Switchblade $REF"
  git -C "$SWITCHBLADE" fetch --quiet --depth 1 "$URL" "$REF"
  git -C "$SWITCHBLADE" checkout --quiet --force --detach FETCH_HEAD
fi

ROOT="$SWITCHBLADE"
# shellcheck source=/dev/null
. "$SWITCHBLADE/scripts/toolchain.sh"
if [ ! -x "$BLOOD" ] || ! ensure_std_store 2>/dev/null; then
  echo "setup.sh: installing Blood $BLOOD_TAG"
  "$SWITCHBLADE/scripts/install-toolchain.sh"
fi
load_toolchain
echo "setup.sh: ready (Blood $BLOOD_TAG, Switchblade ${REF:0:7})"
