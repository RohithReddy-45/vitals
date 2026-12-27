# vitals

A system monitor and disk space explorer for the terminal. See what your machine is doing, and find
out what is filling its disk, without leaving the shell.

> [!WARNING]
> **vitals is early alpha, and so is the language it is built with.** Expect bugs, rough edges and
> breaking changes.
>
> - [Blood](https://github.com/anomalyco/blood) describes itself as early pre-alpha, with no backward
>   compatibility before 1.0 and known gaps in its ownership checker. A newer Blood release may not
>   build vitals.
> - vitals can end processes and move files to the trash. Read the confirmation before pressing `y`.
> - It comes with no warranty (see the [license](LICENSE)). Do not rely on it where a mistake would
>   be costly.

[![vitals: dashboard, themes, disk explorer and node_modules cleanup](docs/media/vitals.webp)](docs/media/vitals-demo.mp4)

[Watch the full demo](docs/media/vitals-demo.mp4) (2 minutes, recorded in a throwaway container
with made-up files).

## Features

- **Dashboard** with ring gauges for CPU, memory, disk and temperature, history graphs, per-core
  bars, network traffic and the busiest processes.
- **Space explorer** that shows which folders and files take the room: a sorted tree beside a
  treemap, the largest files and usage by file type.
- **Cleanup**: every folder that can be rebuilt (`node_modules`, `target`, `.venv`, build output),
  with its size and how long the project has been untouched. Mark the ones you do not need and delete
  them.
- **Processes** you can filter, sort by clicking a column title, terminate or kill, with full details
  one key away. Free a port by ending whatever holds it.
- **Per-panel detail** for CPU, memory, disks, network (with listening ports) and sensors.
- **20 themes** with a live preview, mouse support, and an optional transparent background.
- **Light:** around 1% of one CPU core and 4 MB of memory at the default refresh.

## Install

On Linux (x86-64 or arm64) or a Mac with Apple silicon:

```sh
curl -fsSL https://raw.githubusercontent.com/RohithReddy-45/vitals/main/install.sh | sh
```

It downloads the latest release, verifies its checksum and puts `vitals` in `~/.local/bin`. On Linux
it also adds a launcher entry and icon, so your desktop can list it. Read
[install.sh](install.sh) first if you prefer, or download an archive from the
[releases page](https://github.com/RohithReddy-45/vitals/releases) yourself.

On Windows (x86-64), in PowerShell:

```powershell
irm https://raw.githubusercontent.com/RohithReddy-45/vitals/main/install.ps1 | iex
```

It verifies the checksum, puts `vitals.exe` in `%LOCALAPPDATA%\Programs\vitals` and adds that folder
to your PATH. Windows may warn about the program because it is not signed.

### Update

```sh
vitals update
```

It installs the latest release over the copy you ran, after checking the download, and keeps your
settings. Then restart any vitals that is already open. On Linux and macOS it needs `curl` or `wget`.

Version 0.2.0 and earlier have no `update` command. Run the install command above once instead.

### Uninstall

```sh
curl -fsSL https://raw.githubusercontent.com/RohithReddy-45/vitals/main/uninstall.sh | sh
```

It removes the program, launcher entry and icon, and keeps your settings. To delete those as well,
end the command with `| sh -s -- --purge` instead. From a downloaded archive or a clone, run
`sh uninstall.sh`.

On Windows:

```powershell
irm https://raw.githubusercontent.com/RohithReddy-45/vitals/main/uninstall.ps1 | iex
```

Set `$env:VITALS_PURGE = '1'` first to delete your settings too.

### Build from source

vitals is written in [Blood](https://github.com/anomalyco/blood). You need Blood 0.0.23 and Clang 16
or newer. On Windows you also need the Visual Studio Build Tools and the Windows SDK, and Blood's
`install.ps1` in place of the script below.

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/RohithReddy-45/vitals
cd vitals
blood pkg fetch                      # downloads the packages it uses, once
blood build vitals.main -o vitals
```

A binary built this way needs a glibc at least as new as the build machine's. The release downloads
are static and do not.

## Usage

```sh
vitals                    # open the monitor
vitals ~/Projects         # open the space explorer on a folder
vitals --cleanup          # find rebuildable folders under the current folder (or one you name)
vitals --node-modules     # the same, showing node_modules only
vitals --theme nord       # start with a theme (--themes lists them)
vitals --plain            # no Nerd Font icons
vitals update             # install the latest release
vitals --dump 5 ~         # print one panel as text and exit (panels 1-9, --size 140x40)
vitals --help
```

A truecolor terminal is best. Icons need a [Nerd Font](https://www.nerdfonts.com): they are on by
default in kitty, WezTerm and Ghostty, and on Linux when a Nerd Font is installed. Press `i` to turn
them on or off; the choice is remembered. The window must be at least 60x16, and the treemap appears
from 100 columns.

## Panels and keys

`1` Dashboard · `2` CPU · `3` Memory · `4` Disks · `5` Space · `6` Network · `7` Processes · `8` Sensors · `9` cleanup

| Key | Action |
|---|---|
| `tab`, `shift-tab`, or click | Switch panel |
| `space` | Pause |
| `+`, `-` | Refresh faster or slower (0.5 s to 10 s, default 2 s) |
| `t`, `T` | Next theme, theme list |
| `b` | Transparent background |
| `i` | Icons on or off |
| `?`, `q` | Help, quit |

**Processes**

| Key | Action |
|---|---|
| click a column title | Sort by it; click again to reverse |
| `s` | Next sort column |
| `/` | Filter by name, command, user or PID |
| `enter` | Details: full command line, folder, program, ports and more |
| `x`, `K` | Terminate (SIGTERM), kill (SIGKILL) |

**Network**

Select a listening port with the arrows or a click. `enter` shows the process holding it, and `x` or
`K` ends it. Ports held by other users' processes show no owner unless vitals runs as administrator.

On the dashboard, clicking the CPU or Memory card sorts the process list by it.

**Space**

| Key | Action |
|---|---|
| `enter`, `→` | Open folder |
| `backspace`, `←` | Go up |
| `v` | Switch between tree, largest files and file types |
| `r`, `~`, `/` | Rescan, scan home, scan the whole disk |
| `esc` | Stop a scan and show what was found |
| `d` | Move to trash |

Signals, trash and deleting always ask for confirmation. Trash only accepts items inside your home
folder, and the space frees when you empty the trash.

**Cleanup**

Panel `9` lists the folders under the scan that can be rebuilt or downloaded again. "Changed" is how
long ago a file in the project around one was last edited.

![The cleanup panel with two stale projects marked](docs/media/node_modules.png)

| Folder | Listed when |
|---|---|
| `node_modules`, `__pycache__`, `.pytest_cache`, `.mypy_cache`, `.ruff_cache`, `DerivedData`, `_cacache` | it has that name |
| `target` | `Cargo.toml` or `pom.xml` is beside it |
| `.venv`, `venv` | it holds `pyvenv.cfg` |
| `.next`, `.nuxt`, `.svelte-kit`, `.turbo`, `.parcel-cache` | `package.json` is beside it |
| `.gradle`, `.zig-cache`, `zig-out` | the build file is beside it |
| `build`, `dist` | a project file is beside it **and Git ignores it** |

Nothing that Git tracks is ever listed. What is already in a trash, pnpm's own store and Android
`CMakeFiles` output are left out, and so are folders under 1 MiB (except your own `node_modules`).

| Key | Action |
|---|---|
| `space`, or click the circle | Mark or unmark |
| `a` | Mark everything of yours on screen, or clear the marks |
| `x` | Delete the marked folders, or the selected one |
| `s`, or click a column title | Sort by size or by longest untouched |
| `f` | Show one kind of folder at a time |
| `enter`, `→` | Show the project in the Space tree; `←` there brings you back |
| `d` | Move to trash |
| `esc` | Stop after the folder being deleted |

`x` is the one thing in vitals that **deletes for good**: nothing goes to the trash, and you rebuild
or reinstall to get it back. The rules above are checked again just before deleting, and links inside
are removed without being followed.

Folders marked **careful** may belong to an installed program rather than a project of yours, such as
editor extensions, global packages and tools' own environments (anything in a hidden or system
folder, or a `node_modules` with no `package.json` beside it). `a` skips them; deleting one can break
that program. With pnpm, files are shared with its store, so you may get back less than the size
shown.

## Themes

Catppuccin (Mocha, Macchiato, Latte), Tokyo Night and Storm, Gruvbox dark and light, Dracula, Nord,
Rosé Pine and Dawn, One Dark, Solarized dark and light, Everforest, Kanagawa, Monokai Pro, Ayu
Mirage, GitHub Dark and Synthwave '84. Press `T` to preview them.

![Theme list over the dashboard](docs/media/themes.png)

## Platform support

| System | State |
|---|---|
| Linux x86-64 | Supported. Tested on an Arch-based desktop and in Alpine, Debian, Ubuntu, Fedora, Arch, openSUSE, Rocky, Void, NixOS and BusyBox containers |
| Linux arm64 | Builds and tests pass in CI on GitHub's ARM runners, and the download runs there. Not tried on a desktop |
| macOS 15+ (Apple silicon) | Preview. Built and tried on a virtual Mac running macOS 26, including deleting `node_modules` |
| Windows 10/11 x86-64 | Preview. The download is installed, updated and removed in CI on Windows Server 2025, and tried on Windows Server 2022, not yet on Windows 10 or 11. |
| Intel Macs | Not supported: Blood's standard library does not build for them |

Reports from macOS and Windows are very welcome.

What each system provides:

| | Linux | macOS | Windows |
|---|---|---|---|
| Per-core CPU | yes | yes | yes |
| Temperatures and fans | yes | no | no |
| Disk read and write rates | yes | yes | yes |
| Process owners | yes | yes | your own; all of them as administrator |
| GPU | Intel clock speed, AMD load | no | no |
| Sizes in Space | allocated blocks | allocated blocks | file lengths |
| Trash | `gio`, else the freedesktop trash | the Mac's Trash | Recycle Bin |

## Configuration

Theme, icons, transparency and refresh speed are remembered when you change them:

```ini
# ~/.config/vitals/config  (%APPDATA%\vitals\config on Windows)
theme=catppuccin mocha
icons=auto
see-through=off
refresh=2000
```

`icons` is `auto`, `nerd` (always on) or `off`.

**Transparency** stops vitals painting its own background, so a translucent terminal (kitty's
`background_opacity`, for one) shows through. It changes nothing in an opaque terminal.

To open vitals with a key:

```conf
# Hyprland
bind = SUPER, Escape, exec, kitty --class vitals -e vitals
```

```kdl
// niri, inside binds { }
Mod+Escape { spawn "kitty" "--class" "vitals" "-e" "vitals"; }
```

## How sizes are counted

- Space reports allocated blocks, as `du` does (file lengths on Windows). On Btrfs, shared extents
  and compression mean this can differ from `df`.
- Hard links count once (except on Windows), symlinks are not followed, and other filesystems are
  skipped.
- Past a million entries, files under 64 KiB are summed into one "smaller files" row per folder, so
  totals stay exact and memory stays bounded.
- Names that are not valid UTF-8 are neither listed nor counted.

## Performance

Measured on an 8-thread laptop with about 500 processes at the default 2 s refresh: 0.7% to 1% of
one core and about 4 MB of memory, with a short burst at each refresh. A scanned tree stays in
memory until you rescan, roughly 110 MB for 500,000 files.

Scanning reads folders on four threads, so for a few seconds it uses a couple of cores. On the same
laptop, with the disk cache warm, 3.7 million files take about 8 seconds.

## Building for other systems

From a Linux machine, with `zig` and `llvm-dlltool` installed:

```sh
scripts/dist.sh                 # everything, into dist/
scripts/dist.sh linux-x64       # one target
```

## Contributing

Bug reports, platform testing, themes and fixes are all welcome. Start with
[CONTRIBUTING.md](CONTRIBUTING.md); [docs/architecture.md](docs/architecture.md) explains how the
code is laid out.

## License

[MIT](LICENSE)
