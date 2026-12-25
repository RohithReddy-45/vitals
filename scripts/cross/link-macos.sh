#!/bin/sh
# Blood's C compiler for macOS targets: clang compiles, zig links (it ships libSystem stubs).
for a in "$@"; do [ "$a" = "-c" ] && exec clang "$@"; done
link=0; for a in "$@"; do [ "$a" = "-o" ] && link=1; done
[ $link = 1 ] || exec clang "$@"
arch=aarch64
n=$#
while [ $n -gt 0 ]; do
  a=$1; shift; n=$((n - 1))
  case "$a" in
    --target=x86_64-*) arch=x86_64 ;;
    --target=*|-F/*|-Wl,-x) ;;
    *) set -- "$@" "$a" ;;
  esac
done
exec zig cc -target "$arch-macos.15.0" "$@"
