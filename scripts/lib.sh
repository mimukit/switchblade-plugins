# Shared paths and checks. Source this file, do not run it.
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SWITCHBLADE="$REPO/.toolchain/switchblade"

die() {
  echo "$(basename "$0"): $*" >&2
  exit 1
}

# Set BLOOD to the pinned compiler and export its standard library path.
load_toolchain() {
  [ -f "$SWITCHBLADE/scripts/toolchain.sh" ] || die "the toolchain is missing. Run scripts/setup.sh first."
  [ "$(git -C "$SWITCHBLADE" rev-parse HEAD)" = "$(cat "$REPO/SWITCHBLADE_REF")" ] ||
    die "the toolchain does not match SWITCHBLADE_REF. Run scripts/setup.sh first."
  ROOT="$SWITCHBLADE"
  # shellcheck source=/dev/null
  . "$SWITCHBLADE/scripts/toolchain.sh"
  [ -x "$BLOOD" ] || die "the compiler is missing. Run scripts/setup.sh first."
  ensure_std_store
}

# Fail unless $1 names a plugin in this repo.
require_plugin() {
  case "$1" in
    "" | *[!a-z0-9_-]*) die "bad plugin name '$1'" ;;
  esac
  [ -f "$REPO/plugins/$1/plugin.blood" ] || die "no plugin named '$1' in plugins/"
}

# Print the name of each plugin, one per line.
all_plugins() {
  local file
  for file in "$REPO"/plugins/*/plugin.blood; do
    [ -f "$file" ] && basename "$(dirname "$file")"
  done
}
