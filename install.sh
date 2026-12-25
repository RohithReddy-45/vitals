#!/bin/sh
# Installs vitals from the GitHub releases, for Linux and Apple silicon Macs.
#
#   curl -fsSL https://raw.githubusercontent.com/RohithReddy-45/vitals/main/install.sh | sh
#
# VITALS_VERSION=v0.1.0   install that release rather than the latest
# VITALS_BIN_DIR=DIR      where the program goes (default ~/.local/bin)
set -eu

die() { echo "vitals install: $*" >&2; exit 1; }

fetch() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" -o "$2" || die "could not download $1"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$2" "$1" || die "could not download $1"
  else
    die "needs curl or wget"
  fi
}

# Everything runs from here, so a half-downloaded script does nothing.
main() {
  repo=RohithReddy-45/vitals
  system=$(uname -s) machine=$(uname -m)
  case "$system-$machine" in
    Linux-x86_64) target=linux-x64 ;;
    Linux-aarch64 | Linux-arm64) target=linux-arm64 ;;
    Darwin-arm64) target=macos-arm64 ;;
    *) die "no download for $system $machine; see https://github.com/$repo#build-from-source" ;;
  esac
  if [ -n "${VITALS_VERSION:-}" ]; then
    base=https://github.com/$repo/releases/download/$VITALS_VERSION
  else
    base=https://github.com/$repo/releases/latest/download
  fi
  base=${VITALS_BASE_URL:-$base}

  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  name=vitals-$target
  fetch "$base/$name.tar.gz" "$tmp/$name.tar.gz"
  fetch "$base/SHA256SUMS" "$tmp/SHA256SUMS"

  grep "  $name.tar.gz\$" "$tmp/SHA256SUMS" >"$tmp/expected" || die "no checksum listed for $name.tar.gz"
  if command -v sha256sum >/dev/null 2>&1; then
    (cd "$tmp" && sha256sum -c expected >/dev/null 2>&1) || die "checksum mismatch, nothing installed"
  else
    (cd "$tmp" && shasum -a 256 -c expected >/dev/null 2>&1) || die "checksum mismatch, nothing installed"
  fi
  tar -xzf "$tmp/$name.tar.gz" -C "$tmp"

  bin=${VITALS_BIN_DIR:-$HOME/.local/bin}
  mkdir -p "$bin"
  cp "$tmp/$name/vitals" "$bin/vitals.new"
  chmod 755 "$bin/vitals.new"
  # A rename replaces a running copy safely.
  mv -f "$bin/vitals.new" "$bin/vitals"

  if [ "$system" = Linux ]; then
    data=${XDG_DATA_HOME:-$HOME/.local/share}
    mkdir -p "$data/applications" "$data/icons/hicolor/scalable/apps"
    cp "$tmp/$name/vitals.svg" "$data/icons/hicolor/scalable/apps/vitals.svg"
    # The full path, because desktop sessions do not always have ~/.local/bin on PATH.
    while IFS= read -r line; do
      [ "$line" = Exec=vitals ] && line="Exec=\"$bin/vitals\""
      printf '%s\n' "$line"
    done <"$tmp/$name/vitals.desktop" >"$data/applications/vitals.desktop"
  fi

  echo "installed $("$bin/vitals" --version) to $bin/vitals"
  echo "note: this is an early alpha, built with Blood, which is itself pre-alpha. Expect bugs."
  case ":$PATH:" in
    *":$bin:"*) ;;
    *) echo "add it to your PATH:  export PATH=\"$bin:\$PATH\"" ;;
  esac
}

main "$@"
