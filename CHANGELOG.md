# Changelog

## Unreleased

- `vitals update` installs the latest release over the copy you are running (Linux and macOS).

- macOS: load for each core, and disk read and write rates.
- Without a Nerd Font, vitals no longer prints empty boxes. Icons are on by default only where they
  will draw (kitty, WezTerm, Ghostty, or Linux with a Nerd Font); elsewhere press `i`. The screen
  without them has chip-shaped labels, short tab names and coloured markers.
- Windows: missing process owners and figures show as "-" instead of blank or 0, and long names have
  more room.
- Windows: switching icons off in the old console no longer leaves their boxes behind.

Fixes from test runs on a Mac and on Windows:

- Sensors: the kernel was labelled "Linux" on macOS, and the core count showed 0.
- macOS: thread counts were always 0.
- Dashboard: every process was counted as "running".
- Starting with `--plain`, `--see-through` or `--theme` could save that choice for later launches. If
  icons are still off, press `i` once.
- `--dump 42` showed the Dashboard, and a folder that does not exist looked empty. Both are errors now.
- macOS: total CPU comes from the kernel's counters, so it reacts at once and includes system time.
- macOS: port owners are no longer cut to nine letters.
- The Dashboard keeps the figures beside its rings in windows from about 120 columns.
- The last tab could be cut off at some window widths.
- One server listening on IPv4 and IPv6 was listed twice on macOS and Windows.
- Readings a system does not provide (temperatures, disk rates, some memory rows) are left out or
  marked "not available" instead of showing 0.
- `node_modules`: the 1985 dates that packages ship with no longer count as when a project changed.

## 0.2.0 (2026-12-26)

- A `node_modules` panel, and `--node-modules` to open it: sizes, how long each project has
  been untouched, and deleting one or many for good (Linux and macOS; never yet run on a Mac).
- Scanning reads folders in parallel: about a third less waiting on a warm disk, or better.
- Fixed process memory being under-reported on ARM kernels with 16 or 64 KiB pages.

## 0.1.0 (2026-12-26)

First version.

- Dashboard, CPU, Memory, Disks, Space, Network, Processes and Sensors panels.
- Disk space explorer with treemap, largest files, file types, cleanup and move to trash.
- Click-to-sort process list with filter, terminate and kill.
- 20 themes, mouse support, transparency and saved preferences.
- Static Linux downloads, a preview macOS download, install and uninstall scripts and a desktop launcher entry.
- Windows builds from source only; its interactive screen does not work yet.
