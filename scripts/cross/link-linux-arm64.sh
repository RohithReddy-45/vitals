#!/bin/sh
# Blood's C compiler for static arm64 Linux: clang compiles, zig links with its own musl.
for a in "$@"; do [ "$a" = "-c" ] && exec clang "$@"; done
link=0; for a in "$@"; do [ "$a" = "-o" ] && link=1; done
[ $link = 1 ] || exec clang "$@"
n=$#
while [ $n -gt 0 ]; do
  a=$1; shift; n=$((n - 1))
  case "$a" in
    # The musl paths and the GNU-ld-only switches would confuse zig's linker.
    --target=*|--sysroot=*|--gcc-toolchain=*|-B*|-L*musl*|-fuse-ld=*|-static|-static-pie) ;;
    -Wl,--push-state|-Wl,--pop-state|-Wl,--as-needed|-Wl,-z,*) ;;
    *) set -- "$@" "$a" ;;
  esac
done
exec zig cc -target aarch64-linux-musl -static "$@"
