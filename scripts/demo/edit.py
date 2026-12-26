"""Adds a caption bar and title cards to raw.mp4, and makes the README's animation and stills."""
import json, subprocess

FONT = "/usr/share/fonts/nerd/JetBrainsMonoNerdFont-Regular.ttf"
BOLD = "/usr/share/fonts/nerd/JetBrainsMonoNerdFont-Bold.ttf"
BG = "0x11111b"


def ffmpeg(*args):
    subprocess.run(["ffmpeg", "-y", "-v", "error", *args], check=True)


def words(name, text):
    path = f"/tmp/{name}.txt"
    with open(path, "w") as f:
        f.write(text)
    return path


def draw(name, text, size, color, y, font=FONT, when=None):
    enable = f":enable='between(t,{when[0]:.2f},{when[1]:.2f})'" if when else ""
    return (f"drawtext=fontfile={font}:textfile={words(name, text)}:fontsize={size}:fontcolor={color}"
            f":x=(w-text_w)/2:y={y}{enable}")


info = json.load(open("/out/scenes.json"))
scenes, total = info["scenes"], info["total"]
chain = [f"pad=1920:1080:0:0:color={BG}"]
for i, s in enumerate(scenes):
    end = scenes[i + 1]["at"] if i + 1 < len(scenes) else total
    chain.append(draw(f"c{i}", s["caption"], 34, "0xcdd6f4", 1022, when=(s["at"], end)))
enc = ["-c:v", "libx264", "-preset", "slow", "-crf", "24", "-pix_fmt", "yuv420p", "-r", "24", "-an"]
ffmpeg("-i", "/out/raw.mp4", "-vf", ",".join(chain), *enc, "/tmp/body.mp4")

for name, seconds, lines in (
    ("intro", 2.6, [("vitals", 150, "0xf38ba8", 360, BOLD),
                    ("a system monitor and disk space explorer for the terminal", 40, "0xcdd6f4", 580, FONT)]),
    ("outro", 3.0, [("vitals", 110, "0x89b4fa", 390, BOLD),
                    ("Open source under the MIT license", 40, "0xcdd6f4", 580, FONT),
                    ("written in Blood", 30, "0x6c7086", 660, FONT)]),
):
    text = ",".join(draw(f"{name}{i}", t, size, color, y, font) for i, (t, size, color, y, font) in enumerate(lines))
    ffmpeg("-f", "lavfi", "-i", f"color=c={BG}:s=1920x1080:r=24:d={seconds}", "-vf", text, *enc, f"/tmp/{name}.mp4")

with open("/tmp/list.txt", "w") as f:
    f.write("".join(f"file '/tmp/{n}.mp4'\n" for n in ("intro", "body", "outro")))
ffmpeg("-f", "concat", "-safe", "0", "-i", "/tmp/list.txt", "-c", "copy", "-movflags", "+faststart", "/out/vitals-demo.mp4")


def at(prefix):
    return next(s["at"] for s in scenes if s["caption"].startswith(prefix))


# Stills from the moments that show each feature best.
for name, when in (("dashboard", at("A live") + 6), ("space", at("Space: find") + 6.5),
                   ("themes", at("20 themes") + 5), ("processes", at("Processes") + 9),
                   ("node_modules", at("Sort by age") + 5)):
    ffmpeg("-ss", f"{when:.2f}", "-i", "/out/raw.mp4", "-frames:v", "1", "-vf", "scale=1600:-1:flags=lanczos",
           f"/out/{name}.png")

# The README plays a short loop: dashboard, themes, the disk explorer, then node_modules.
cuts = [(at("A live") + 2, 4), (at("20 themes") + 1, 6.5), (at("Space: find") + 3.5, 4), (at("node_modules:") + 1, 3), (at("x deletes") + 1, 5)]
parts = "".join(f"[0:v]trim=start={a:.2f}:duration={d},setpts=PTS-STARTPTS[v{i}];" for i, (a, d) in enumerate(cuts))
joined = "".join(f"[v{i}]" for i in range(len(cuts)))
ffmpeg("-i", "/out/raw.mp4", "-filter_complex",
       f"{parts}{joined}concat=n={len(cuts)}:v=1[c];[c]fps=8,scale=1200:-1:flags=lanczos[s]",
       "-map", "[s]", "-c:v", "libwebp_anim", "-lossless", "0", "-quality", "70", "-loop", "0", "/out/vitals.webp")
