# Contributing to vitals

Thanks for helping. The most useful contributions right now are testing on macOS and Windows, and
reports from hardware and distributions we have not seen.

## Set up

You need [Blood](https://github.com/anomalyco/blood) 0.0.25 and Clang 16 or newer.

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh --version 0.0.25
export PATH="$HOME/.blood/bin:$PATH"
blood pkg fetch          # once, in the cloned repository
```

Blood is pre-alpha and changes without backward compatibility, so use the version above.
`blood guide` documents the language offline.

## Work on it

```sh
blood check                              # types and ownership
blood test                               # tests
blood lint                               # advice and warnings
blood build vitals.main -o vitals        # binary
./vitals --dump 1 --size 150x40          # one panel as text, no terminal needed
```

See [docs/architecture.md](docs/architecture.md) for where things live.

## Ground rules

- **Keep parsers and painting pure.** Parsers take text, `paint` takes state, `on_key` and
  `on_mouse` return commands. That is what makes them testable.
- **Add a test with each change.** Feed parsers a real sample of the output they read.
- **Mind narrow windows.** Unsigned arithmetic traps on underflow. The size-sweep test paints every
  panel at many sizes; keep new panels inside it.
- **Keep the refresh cheap.** Read per-process files once, and throttle anything slow.
- **Free data on the thread that made it.** With Blood 0.0.23, a large value freed on another thread
  leaks. Scan results are sent back to the scanner to be dropped.
- **Nothing destructive without a confirmation.** The only thing that deletes permanently is the
  cleanup panel, and it must stay limited to the folder names in `cleanup.blood`, proven rebuildable,
  with nothing Git tracks, without following links.
- **Say what you tested.** If you could not run something on a platform, write that in the pull
  request.

## Adding a theme

In `src/theme.blood`, add the name to `theme_names()` and its palette to `theme_at()` in the same
position, then raise `THEME_COUNT`. Use the theme's published colours and link the source in your
pull request.

## Pull requests

1. Fork and branch from `main`.
2. Make sure `blood check` and `blood test` pass.
3. Describe what changed and why, with a screenshot or `--dump` output for visual changes.

Do not commit binaries or `dist/`. By contributing you agree that your work is released under the
[MIT license](LICENSE), and that you follow the [code of conduct](CODE_OF_CONDUCT.md).

## Releasing

1. Set the same version in `package.blood` and `src/main.blood`, and update `CHANGELOG.md`.
2. Write `docs/release-notes/vX.Y.Z.md`.
3. Run `scripts/package.sh`, which builds `dist/release/` with checksums (needs `zig` and `zip`).
   CI builds the same files on every change and runs them on Windows and ARM Linux.
4. Publish:

```sh
gh release create vX.Y.Z dist/release/* --title "vitals X.Y.Z (alpha)" --notes-file docs/release-notes/vX.Y.Z.md
```

Do not add `--prerelease` while there is no stable release: `install.sh` downloads the "latest"
release, and GitHub never counts a prerelease as latest.

## Re-recording the demo

`scripts/demo/run.sh PATH/TO/vitals-linux-x64 OUTPUT_DIR` records the video inside a Docker
container with invented files, so nothing from your machine appears in it. It is best run on a
disposable machine. Copy the results into `docs/media/`.
