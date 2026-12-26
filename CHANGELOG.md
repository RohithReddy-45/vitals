# Changelog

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
