#!/bin/sh
# Builds the release downloads and their checksums into dist/release/.
# Only systems that vitals is known to build for are included; see the README.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
targets="linux-x64 linux-arm64 macos-arm64 windows-x64"

package=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' package.blood)
program=$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' src/main.blood)
[ "$package" = "$program" ] || { echo "version differs: package.blood $package, main.blood $program" >&2; exit 1; }

# shellcheck disable=SC2086
sh scripts/dist.sh $targets
out=dist/release
mkdir -p "$out"
rm -f "$out"/*.tar.gz "$out"/*.zip "$out"/SHA256SUMS
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

for target in $targets; do
  dir=$stage/vitals-$target
  mkdir -p "$dir"
  cp LICENSE README.md "$dir/"
  if [ "$target" = windows-x64 ]; then
    cp "dist/vitals-$target.exe" "$dir/vitals.exe"
    cp uninstall.ps1 "$dir/"
    (cd "$stage" && zip -qrX "$root/$out/vitals-$target.zip" "vitals-$target")
    continue
  fi
  cp "dist/vitals-$target" "$dir/vitals"
  cp uninstall.sh "$dir/"
  case "$target" in linux-*) cp assets/vitals.desktop assets/vitals.svg "$dir/" ;; esac
  # No user or group names from the build machine end up in the archive.
  tar -C "$stage" --sort=name --owner=0 --group=0 --numeric-owner -czf "$out/vitals-$target.tar.gz" "vitals-$target"
done
(cd "$out" && sha256sum ./*.tar.gz ./*.zip | sed 's# \./# #' >SHA256SUMS)
echo "version $package"
ls -l "$out"
