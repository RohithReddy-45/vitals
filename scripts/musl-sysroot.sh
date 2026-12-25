#!/bin/sh
# usage: musl-sysroot.sh x86_64|aarch64 DIR
# Unpacks Alpine's musl headers and libraries into DIR, for static Linux builds.
set -eu
arch=$1; out=$2
repo=https://dl-cdn.alpinelinux.org/alpine/latest-stable/main/$arch
mkdir -p "$out"
tmp=$(mktemp -d)
curl -fsSL "$repo/APKINDEX.tar.gz" | tar -xzf - -C "$tmp" APKINDEX
for pkg in musl musl-dev linux-headers; do
  version=$(awk -v want="$pkg" 'BEGIN { RS = ""; FS = "\n" }
    { name = ""; v = ""; for (i = 1; i <= NF; i++) { if ($i ~ /^P:/) name = substr($i, 3); if ($i ~ /^V:/) v = substr($i, 3) }
      if (name == want) print v }' "$tmp/APKINDEX")
  curl -fsSL "$repo/$pkg-$version.apk" -o "$tmp/$pkg.apk"
  tar -xzf "$tmp/$pkg.apk" -C "$out" --exclude='.*' 2>/dev/null
done
rm -rf "$tmp"
