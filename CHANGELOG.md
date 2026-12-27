# Changelog

## Unreleased

- Builds with Blood 0.0.25.

## 0.4.0 (2026-12-27)

- The `node_modules` panel is now **cleanup**: it also lists `target`, `.venv`, build output and
  caches, only with proof that each can be rebuilt and never anything Git tracks. `f` shows one kind
  at a time, and `--cleanup` opens it. It replaces the cleanup view inside Space.
- Network: select a listening port and end the process holding it.
- Processes: `enter` shows the full command line, working folder, program, ports and more.

## 0.3.1 (2026-12-26)

- Windows: `node_modules` can be deleted for good, as on Linux and macOS.
- Windows: protected processes show CPU and memory, processes show their state and owner, and disks
  show read and write rates.

## 0.3.0 (2026-12-26)

- A Windows (x86-64) download, with `install.ps1`, `uninstall.ps1` and `vitals update`.
- ARM Linux is now tested in CI, both a native build and the download.
- Windows: the old console gets full colour instead of a bright blue 16-colour version, and no
  boxes where small bars should be.

## 0.2.2 (2026-12-26)

- The `node_modules` list no longer fills up with folders nobody would delete: those in a trash,
  inside pnpm's store, or in Android build output, and ones under 1 MiB belonging to installed tools. The
  panel says how many it left out.

## 0.2.1 (2026-12-26)

### Added

- `vitals update` installs the latest release over the copy you are running (Linux and macOS).
- macOS: load for each core, and disk read and write rates.

### Changed

- Icons are on by default only where they will draw (kitty, WezTerm, Ghostty, or Linux with a Nerd
  Font); elsewhere press `i`. The screen without them has chip-shaped labels, short tab names and
  coloured markers, and no more empty boxes.
- macOS: total CPU comes from the kernel's counters, so it reacts at once and includes system time.
- Readings a system does not provide are left out or marked "not available" instead of showing 0.
  Windows shows "-" for process owners and figures it cannot read.

### Fixed

- Sensors: the kernel was labelled "Linux" on macOS, and the core count showed 0.
- macOS: thread counts were always 0, and port owners were cut to nine letters.
- Dashboard: every process was counted as "running", and the figures beside the rings vanished in
  windows of about 125 columns.
- The last tab could be cut off at some window widths.
- Starting with `--plain`, `--see-through` or `--theme` could save that choice for later launches. If
  icons are still off, press `i` once.
- `--dump 42` showed the Dashboard, and a folder that does not exist looked empty. Both are errors now.
- One server listening on IPv4 and IPv6 was listed twice on macOS and Windows.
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
