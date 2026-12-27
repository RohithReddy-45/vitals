"""Real work for the graphs to show: encoding, compression, downloads, disk writes and a CPU wave."""
import math, multiprocessing, os, subprocess, time


def wave(phase):
    while True:
        busy = 0.5 + 0.45 * math.sin(time.time() / 4 + phase)
        stop = time.time() + 0.1 * busy
        while time.time() < stop:
            pass
        time.sleep(0.1 * (1 - busy))


def loop(command):
    subprocess.Popen(["sh", "-c", f"while :; do {command}; sleep 1; done"],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


loop("nice ffmpeg -v error -f lavfi -i testsrc2=size=960x540:rate=30 -t 40 -threads 1 -c:v libx264 -preset veryfast -f null -")
loop("head -c 120M /dev/urandom | nice gzip -6")
loop("curl -s --limit-rate 3M -o /dev/null https://deb.debian.org/debian/dists/trixie/main/Contents-amd64.gz; sleep 2")
loop("dd if=/dev/zero of=/tmp/io.bin bs=1M count=120 conv=fdatasync; sleep 3; rm -f /tmp/io.bin")
# Something listening, for the ports list.
loop("python3 -m http.server 3000 --bind 0.0.0.0 --directory /tmp")
loop("python3 -m http.server 8080 --bind 127.0.0.1 --directory /tmp")
# A forgotten dev server, for the demo to end from the ports list: started once, so it stays gone.
subprocess.Popen(["python3", "-m", "http.server", "5173", "--bind", "0.0.0.0", "--directory", "/tmp"],
                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
held = bytearray(600 * 1024 * 1024)
held[::4096] = b"x" * len(held[::4096])
for i in range(2):
    multiprocessing.Process(target=wave, args=(i * 2.2,), daemon=True).start()
while True:
    time.sleep(60)
