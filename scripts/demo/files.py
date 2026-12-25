"""Invents a developer's home directory for the Space panel. Blocks are allocated, not written."""
import os, random, sys

random.seed(7)
HOME = sys.argv[1]
KB, MB = 1024, 1024 * 1024


def make(path, size):
    full = os.path.join(HOME, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "wb") as f:
        os.posix_fallocate(f.fileno(), 0, max(1, int(size)))


def many(folder, count, ext, low, high):
    for i in range(count):
        make(f"{folder}/{i:04d}.{ext}", random.randint(int(low), int(high)))


for app, packages in (("webshop", 260), ("dashboard", 140)):
    for p in range(packages):
        many(f"projects/{app}/node_modules/pkg-{p:03d}", random.randint(3, 14), "js", 2 * KB, 120 * KB)
    many(f"projects/{app}/src", 60, "ts", 2 * KB, 30 * KB)
many("projects/api/target/debug/deps", 70, "rlib", 2 * MB, 14 * MB)
many("projects/api/src", 40, "rs", 2 * KB, 40 * KB)
for name, size in (("train.tar.gz", 310), ("validation.tar.gz", 90), ("embeddings.bin", 220)):
    make(f"projects/model/datasets/{name}", size * MB)
for i in range(4):
    make(f"projects/model/checkpoints/epoch-{i + 1}.bin", (70 + 15 * i) * MB)
for name, size in (("launch-talk.mp4", 260), ("screen-recording.mkv", 140), ("drone.mov", 95)):
    make(f"videos/{name}", size * MB)
many("photos/2026", 180, "jpg", 1 * MB, 4 * MB)
for name, size in (("distro.iso", 340), ("assets.zip", 80), ("backup.tar.zst", 120)):
    make(f"downloads/{name}", size * MB)
many(".cache/pip/wheels", 90, "whl", 200 * KB, 4 * MB)
many("documents", 70, "pdf", 40 * KB, 2 * MB)
