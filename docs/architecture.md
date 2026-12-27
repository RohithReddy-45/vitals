# Architecture

vitals paints directly onto the cell grid of Blood's `terminal` package. The frame encoder sends
only the cells that changed.

## Flow

```
 /proc, /sys, system tools ──> collect*  ──> Sample ──> App ──> paint ──> terminal
                                                         ^
 keys and mouse ──> input ──> Command ──> main loop ─────┘
 scan request  ──> scanner task ──> Tree ──> App
```

The UI thread samples on a timer and paints only when something changed. One background task walks
the disk and reports progress through atomics, so the interface never blocks. Finished-with trees go
back to that task to be freed.

## Files in `src/`

| File | Contents |
|---|---|
| `main.blood` | Arguments, event loop, scanner task |
| `app.blood` | State, history, sorting |
| `input.blood` | Keys and mouse to state changes and commands |
| `collect.blood` | Shared types, rates, Linux readers |
| `collect_macos.blood` | macOS readers, from the output of system tools |
| `collect_windows.blood` | Windows readers, from kernel32, ntdll and iphlpapi calls |
| `platform.blood` | Paths, signals and trash |
| `scan.blood` | Disk scanner and tree |
| `update.blood` | `vitals update` |
| `cleanup.blood` | Finding rebuildable folders and deleting them |
| `panel_cleanup.blood` | The cleanup panel |
| `detail.blood` | Reading one process's details |
| `panel_detail.blood` | The details view |
| `prefs.blood` | The config file |
| `draw.blood` | Cards, meters, rings, braille graphs, big digits |
| `theme.blood`, `fmt.blood` | Colours, number formatting |
| `panel_*.blood` | The screens |
| `vitals_tests.blood` | Tests |

## Choices

- **Sizes** come from allocated blocks. Children are stored after their parent, so one backward pass
  totals every folder.
- **Layout** is integer only. Ring gauges use the terminal's reported cell shape to stay round.
- **Data** that is slow to read (sensors, `df`, port owners) is read less often than the rest.
