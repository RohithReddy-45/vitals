#!/bin/sh
# usage (on a Linux machine with Docker): run.sh PATH/TO/vitals-linux-x64 OUTPUT_DIR
# Records the demo inside a throwaway container; nothing from the host is visible to it.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
binary=$1; out=$2
mkdir -p "$out"
docker build -q -t vitals-demo "$here" >/dev/null
docker rm -f vitals-demo-run >/dev/null 2>&1 || true
docker create --name vitals-demo-run --hostname devbox --memory 4g --cpus 3 vitals-demo sh -c '
  set -e
  mkdir -p /home/dev /out
  python3 /demo/files.py /home/dev
  cd /home/dev
  python3 /demo/load.py >/dev/null 2>&1 &
  python3 /demo/record.py
  python3 /demo/edit.py
' >/dev/null
docker cp "$here/." vitals-demo-run:/demo
docker cp "$binary" vitals-demo-run:/demo/vitals
docker start -a vitals-demo-run
docker cp vitals-demo-run:/out/. "$out"
docker rm vitals-demo-run >/dev/null
