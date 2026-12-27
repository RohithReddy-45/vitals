"""Invents a developer's home directory for the Space and cleanup panels.

Blocks are allocated, not written.
"""
import os, random, sys, time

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


def project(path, days, packages, high=120):
    """A folder with a `node_modules`, last edited `days` ago."""
    make(f"{path}/package.json", 2 * KB)
    for p in range(packages):
        many(f"{path}/node_modules/pkg-{p:03d}", random.randint(3, 14), "js", 2 * KB, high * KB)
    if not os.path.isdir(os.path.join(HOME, path, "src")):
        many(f"{path}/src", 8, "ts", 2 * KB, 30 * KB)
    edited = time.time() - days * 86400
    for folder, folders, files in os.walk(os.path.join(HOME, path)):
        folders[:] = [f for f in folders if f != "node_modules"]
        for name in files:
            os.utime(os.path.join(folder, name), (edited, edited))


def aged(path, days, skip):
    """Dates a project's own files `days` back, leaving out its rebuildable folder."""
    edited = time.time() - days * 86400
    for folder, folders, files in os.walk(os.path.join(HOME, path)):
        folders[:] = [f for f in folders if f != skip]
        for name in files:
            os.utime(os.path.join(folder, name), (edited, edited))


project("projects/webshop", 1, 0)
project("projects/dashboard", 12, 0)
project("projects/mobile-app", 40, 190)
project("projects/blog", 150, 170, 150)
project("projects/old-portfolio", 430, 230, 150)
# Part of an installed program, so it is flagged and left alone by "mark all".
project(".vscode/extensions/sample.linter-2.1.0", 75, 45)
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

# Things other than node_modules that can be rebuilt, each with what proves it.
make("projects/api/Cargo.toml", 2 * KB)
aged("projects/api", 20, "target")
make("projects/model/.venv/pyvenv.cfg", 1 * KB)
many("projects/model/.venv/lib/python3.13/site-packages/torch", 40, "so", 4 * MB, 11 * MB)
many("projects/model/train", 10, "py", 2 * KB, 20 * KB)
aged("projects/model", 140, ".venv")
make("projects/site/package.json", 2 * KB)
many("projects/site/.next/cache/webpack", 24, "pack", 3 * MB, 8 * MB)
many("projects/site/pages", 12, "tsx", 2 * KB, 20 * KB)
aged("projects/site", 60, ".next")
