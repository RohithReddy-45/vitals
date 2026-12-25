#!/bin/sh
# Removes what install.sh put on this machine, on Linux and macOS.
#
#   curl -fsSL https://raw.githubusercontent.com/RohithReddy-45/vitals/main/uninstall.sh | sh
#
# Your settings are kept. To remove them too:  ... | sh -s -- --purge
#
# VITALS_BIN_DIR=DIR   where the program was installed (default ~/.local/bin)
set -eu

say() { echo "$*"; }
die() { echo "vitals uninstall: $*" >&2; exit 1; }

remove() {
  if [ -e "$1" ] || [ -L "$1" ]; then
    rm -f "$1" || die "could not remove $1"
    say "removed $1"
    found=1
  fi
}

# Everything runs from here, so a half-downloaded script does nothing.
main() {
  purge=0
  for arg in "$@"; do
    case "$arg" in
      --purge) purge=1 ;;
      -h | --help)
        say "usage: uninstall.sh [--purge]   (--purge also deletes your vitals settings)"
        return 0
        ;;
      *) die "unknown option $arg" ;;
    esac
  done
  [ -n "${HOME:-}" ] || die "HOME is not set"

  found=0
  program=${VITALS_BIN_DIR:-$HOME/.local/bin}/vitals
  # Another program may share the name, so only remove one that is recognisably this one.
  if [ -f "$program" ] && ! grep -aq 'system monitor and disk space explorer' "$program"; then
    say "left $program alone: it is a different program called vitals"
  else
    remove "$program"
  fi

  data=${XDG_DATA_HOME:-$HOME/.local/share}
  remove "$data/applications/vitals.desktop"
  remove "$data/icons/hicolor/scalable/apps/vitals.svg"

  settings=${XDG_CONFIG_HOME:-$HOME/.config}/vitals
  if [ "$purge" = 1 ]; then
    remove "$settings/config"
    # Only when empty: anything else in there is not ours to delete.
    rmdir "$settings" 2>/dev/null || true
  elif [ -f "$settings/config" ]; then
    say "kept your settings in $settings (use --purge to delete them)"
  fi

  if [ "$found" = 1 ]; then
    say "vitals is uninstalled"
  else
    say "nothing to remove; if you installed somewhere else, set VITALS_BIN_DIR"
  fi
}

main "$@"
