#!/bin/sh
# Blood's C compiler for the Windows target: clang compiles, zig links against its mingw-w64
# import libraries. Needs VITALS_WINDOWS_LIBS, a directory holding libvitalssync.a.
for a in "$@"; do [ "$a" = "-c" ] && exec clang "$@"; done
link=0; for a in "$@"; do [ "$a" = "-o" ] && link=1; done
[ $link = 1 ] || exec clang "$@"
here=$(dirname "$0")
n=$#
while [ $n -gt 0 ]; do
  a=$1; shift; n=$((n - 1))
  case "$a" in
    --target=*|-fms-runtime-lib=*|-fuse-ld=*|-Wl,*|-llegacy_stdio_definitions|-lmsvcrt|-lucrt|-lvcruntime) ;;
    -lsynchronization) set -- "$@" "$VITALS_WINDOWS_LIBS/libvitalssync.a" ;;
    *) set -- "$@" "$a" ;;
  esac
done
exec zig cc -target x86_64-windows-gnu "$@" "$here/msvc-shim.c"
