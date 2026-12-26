"""Runs vitals in kitty on a virtual screen, drives it with real keys and clicks, and records it.

Run inside the demo container with /demo holding this folder and the `vitals` binary.
Writes /out/raw.mp4 and /out/scenes.json (when each caption applies).
"""
import json, os, subprocess, sys, time

W, H = 1920, 1000
HOME = "/home/dev"
os.environ.update(DISPLAY=":99", LIBGL_ALWAYS_SOFTWARE="1", HOME=HOME, COLORTERM="truecolor")
SOCKET = "unix:/tmp/kitty.sock"


def run(*args, **kw):
    return subprocess.run(args, capture_output=True, text=True, **kw).stdout


def screen():
    return run("kitty", "@", "--to", SOCKET, "get-text").split("\n")


def key(*names, pause=1.0):
    for name in names:
        run("xdotool", "key", "--clearmodifiers", name)
        time.sleep(pause)


def text(chars, pause=1.0):
    run("xdotool", "type", "--delay", "160", chars)
    time.sleep(pause)


def cell():
    """Cell size in pixels, asked of the terminal vitals is running on."""
    import fcntl, struct, termios
    pid = run("pgrep", "-n", "-f", "^/demo/vitals").strip()
    with open(f"/proc/{pid}/fd/0", "rb") as tty:
        rows, cols, xpx, ypx = struct.unpack("4H", fcntl.ioctl(tty, termios.TIOCGWINSZ, bytes(8)))
    return xpx / cols, ypx / rows, cols, rows


def click(needle, pause=2.0, after=0, offset=1):
    """Clicks the first cell of `needle`, searching from screen row `after`."""
    cw, ch, _, _ = cell()
    for row, line in enumerate(screen()):
        if row >= after and needle in line:
            x = int((line.index(needle) + offset + 0.5) * cw)
            y = int((row + 0.5) * ch)
            run("xdotool", "mousemove", str(x), str(y))
            time.sleep(0.6)
            run("xdotool", "click", "1")
            time.sleep(pause)
            return True
    print("not on screen:", needle, file=sys.stderr)
    return False


scenes = []
started = 0.0


def scene(caption):
    scenes.append({"at": time.time() - started, "caption": caption})


# One sample a second, so the history graphs have something to show.
os.makedirs(f"{HOME}/.config/vitals", exist_ok=True)
with open(f"{HOME}/.config/vitals/config", "w") as prefs:
    prefs.write("refresh=1000\n")

with open("/tmp/kitty.conf", "w") as conf:
    conf.write(f"""font_family JetBrainsMono Nerd Font
font_size 15
background #11111b
initial_window_width {W}
initial_window_height {H}
remember_window_size no
window_padding_width 0
allow_remote_control yes
enable_audio_bell no
cursor_blink_interval 0
update_check_interval 0
""")

subprocess.Popen(["Xvfb", ":99", "-screen", "0", f"{W}x{H}x24", "-nolisten", "tcp"], stderr=subprocess.DEVNULL)
time.sleep(2)
subprocess.Popen(["kitty", "--config", "/tmp/kitty.conf", "--listen-on", SOCKET, "/demo/vitals"],
                 cwd=HOME, stderr=subprocess.DEVNULL)
time.sleep(6)
run("xdotool", "mousemove", str(W - 4), str(H - 4))
_, _, cols, rows = cell()
print(f"terminal is {cols} x {rows}", file=sys.stderr)
time.sleep(110)  # let the graphs fill

recorder = subprocess.Popen(
    ["ffmpeg", "-y", "-v", "error", "-f", "x11grab", "-framerate", "24", "-video_size", f"{W}x{H}", "-i", ":99",
     "-c:v", "libx264", "-preset", "ultrafast", "-crf", "16", "/out/raw.mp4"], stdin=subprocess.PIPE)
time.sleep(0.5)
started = time.time()

scene("A live dashboard: CPU, memory, disk, network and the busiest processes")
time.sleep(8)
scene("Click the Memory or CPU card to sort the process list")
click("MEMORY", pause=3)
click("CPU", pause=2.5, after=1)
scene("20 themes with live preview. Press T")
key("shift+t", pause=1.6)
key("Down", "Down", "Down", "Down", "Down", "Down", "Down", pause=0.9)
key("Down", "Down", pause=0.9)
key("Return", pause=2)
key("shift+t", pause=0.6)
for _ in range(9):
    key("Up", pause=0.12)
key("Return", pause=1)
scene("Every core, with its own history")
key("2", pause=6)
scene("Space: find out what is filling your disk")
key("5", pause=0.5)
for _ in range(60):
    if any("largest files" in line for line in screen()):
        break
    time.sleep(0.5)
time.sleep(5)
scene("Open folders, with a treemap alongside")
key("Return", pause=3.5)
key("BackSpace", pause=1.5)
scene("The largest files anywhere underneath")
key("v", pause=4)
scene("Space by file type")
key("v", pause=4)
scene("Folders you can usually rebuild: node_modules, target, caches")
key("v", pause=4)
scene("node_modules: each one with its size and how long the project sat untouched")
key("9", pause=5)
scene("Sort by age, then mark the stale ones with space")
key("s", pause=2.5)
key("space", pause=1.2)
key("space", pause=2)
scene("x deletes them for good, after you confirm")
key("x", pause=3.5)
key("y", pause=4)
scene("Press l to look inside a project, h to come back")
key("s", pause=1.5)
key("l", pause=3.5)
key("h", pause=2.5)
scene("Processes: filter, sort by any column, terminate")
key("7", pause=2.5)
key("slash", pause=0.8)
text("ff", pause=1.2)
key("Return", pause=2)
key("Escape", pause=0.3)
click("MEM ", pause=2.2, after=1, offset=0)
click("CPU%", pause=2.2, after=1, offset=0)
scene("Network traffic and listening ports")
key("6", pause=6)
scene("Help is one key away")
key("1", pause=1.5)
key("shift+question", pause=3.5)
key("Escape", pause=3)
total = time.time() - started

recorder.communicate(input=b"q", timeout=60)
with open("/out/scenes.json", "w") as out:
    json.dump({"scenes": scenes, "total": total}, out)
print(f"recorded {total:.1f}s", file=sys.stderr)
