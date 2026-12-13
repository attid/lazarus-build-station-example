# Lazarus Build Station Example

[![Release](https://github.com/attid/lazarus-build-station-example/actions/workflows/release.yml/badge.svg)](https://github.com/attid/lazarus-build-station-example/actions/workflows/release.yml)

This repository is a small, publishable example that demonstrates how to build a
Lazarus GUI application with the published
[`ghcr.io/attid/lazarus-build-station`](https://ghcr.io/attid/lazarus-build-station)
image family.

The app is intentionally tiny: one main form, a live text preview, and a simple
theme switcher. The non-stock visual dependency is
[`BGRA Controls`](https://github.com/bgrabitmap/bgracontrols), backed by
[`BGRABitmap`](https://github.com/bgrabitmap/bgrabitmap). Both packages are
vendored into `components/` so the example can be inspected and adapted without
an extra package manager step.

A second project, `app-stock/`, has no third-party packages at all: it is a
gallery of stock LCL controls drawn entirely by the widgetset, so it shows what
gtk2, gtk3, qt5 or win32 actually render. See
[Stock (native) controls example](#stock-native-controls-example).

## Repository layout

```text
.
├── README.md
├── LICENSE
├── app/
│   ├── demologic.pas
│   ├── lazarus_build_station_example.lpi
│   ├── lazarus_build_station_example.lpr
│   ├── mainform.lfm
│   └── mainform.pas
├── app-stock/
│   ├── lazarus_build_station_stock.lpi
│   ├── lazarus_build_station_stock.lpr
│   ├── stockmain.lfm
│   └── stockmain.pas
├── components/
│   ├── bgracontrols/
│   └── bgrabitmap/
└── scripts/
    └── build-in-container.sh
```

## External component

- Package: `components/bgracontrols/bgracontrols.lpk`
- Upstream repository: `bgrabitmap/bgracontrols`
- Vendored commit: `a60e16f`
- Required base package: `components/bgrabitmap/bgrabitmap/bgrabitmappack.lpk`
- Base package commit: `44a6526`

The demo uses `TBCButton` and `TBGRAShape` from BGRA Controls. That keeps the
application understandable while still proving that a real external Lazarus
package is available during the build.

## Build with the published image

Pull the published builder image:

```bash
just pull
```

Build and verify all 4 target combinations from a clean checkout:

```bash
just make
```

This runs 4 independent builds:

- `linux/x86_64`
- `win64/x86_64`
- `linux/i386`
- `win32/i386`

The helper uses two architecture-specific published tags under the hood:
`ghcr.io/attid/lazarus-build-station:latest-amd64` for `linux/x86_64` and
`win64/x86_64`, and `ghcr.io/attid/lazarus-build-station:latest-i386` for
`linux/i386` and `win32/i386`.

Each build registers `BGRABitmapPack` and `bgracontrols` inside an isolated
Lazarus config directory and then runs `lazbuild` on
`app/lazarus_build_station_example.lpi`. Built binaries are copied into:

```text
dist/linux-x86_64/
dist/win64-x86_64/
dist/linux-i386/
dist/win32-i386/
```

If you want individual targets instead of the full matrix:

```bash
just make-linux64
just make-win64
just make-linux32
just make-win32
```

## Rebuild after editing locally

Edit the files under `app/`, then rerun `just make`.
The build writes Lazarus unit output into `app/lib/` and final binaries into
`dist/`. For the stock example edit `app-stock/` and run `just make-stock`;
its unit output goes to `app-stock/lib/`.

Useful local helpers:

```bash
just test
just clean
just status
```

`just make` expands to four Docker-backed runs over two published image tags.
The per-target form looks like this:

```bash
docker run --rm \
  -v "$(pwd):/workspace" \
  --user "$(id -u):$(id -g)" \
  -e TARGET_OS=linux \
  -e TARGET_CPU=x86_64 \
  ghcr.io/attid/lazarus-build-station:latest-amd64 \
  bash /workspace/scripts/build-in-container.sh
```

If you want the raw `lazbuild` steps instead of the helper script, this is the
equivalent flow inside the container:

```bash
mkdir -p /tmp/lazarus-build-station-example
lazbuild --pcp=/tmp/lazarus-build-station-example -B /workspace/components/bgrabitmap/bgrabitmap/bgrabitmappack.lpk
lazbuild --pcp=/tmp/lazarus-build-station-example --add-package-link /workspace/components/bgrabitmap/bgrabitmap/bgrabitmappack.lpk
lazbuild --pcp=/tmp/lazarus-build-station-example -B /workspace/components/bgracontrols/bgracontrols.lpk
lazbuild --pcp=/tmp/lazarus-build-station-example --add-package-link /workspace/components/bgracontrols/bgracontrols.lpk
lazbuild --pcp=/tmp/lazarus-build-station-example -B /workspace/app/lazarus_build_station_example.lpi
```

## Stock (native) controls example

`app-stock/` runs the same builder workflow without any third-party package.
Every control on its pages is a stock LCL control — `TMainMenu`, `TToolBar`,
`TPageControl`, `TEdit`, `TComboBox`, `TRadioGroup`, `TListView`, `TTreeView`,
`TCheckListBox`, `TStringGrid`, `TPaintBox`, `TImage` and the common dialogs —
so what you see is what the widgetset itself draws. The layout relies on
`Align`, so it survives HiDPI scaling and resizing, and the status bar and the
Info page report the widgetset, LCL and FPC versions, screen size and DPI.

Use it to compare widgetsets on the same code:

```bash
just make-stock
```

This builds six variants:

- `linux/x86_64` → `dist/linux-x86_64-stock/` (default widgetset, gtk2)
- `win64/x86_64` → `dist/win64-x86_64-stock/`
- `linux/i386` → `dist/linux-i386-stock/`
- `win32/i386` → `dist/win32-i386-stock/`
- `linux/x86_64` with the gtk3 image → `dist/linux-x86_64-stock-gtk3/`
- `linux/x86_64` with the qt5 image → `dist/linux-x86_64-stock-qt5/`

Individual recipes: `just make-stock-linux64`, `make-stock-win64`,
`make-stock-linux32`, `make-stock-win32`, `make-stock-gtk3`, `make-stock-qt5`.

The helper script takes the project from environment variables. This is the
gtk3 form; `WIDGETSET` becomes `lazbuild --ws=<name>`, and `VARIANT` only names
the output directory (`dist/<target>-<variant>`):

```bash
docker run --rm \
  -v "$(pwd):/workspace" \
  --user "$(id -u):$(id -g)" \
  -e TARGET_OS=linux \
  -e TARGET_CPU=x86_64 \
  -e PROJECT_FILE=/workspace/app-stock/lazarus_build_station_stock.lpi \
  -e PACKAGES="" \
  -e WIDGETSET=gtk3 \
  -e VARIANT=stock-gtk3 \
  ghcr.io/attid/lazarus-build-station:latest-amd64-gtk3 \
  bash /workspace/scripts/build-in-container.sh
```

### Known widgetset quirks (Lazarus 4.8)

Observed with this example on a virtual X display with the default theme of
each image; re-check before relying on a control:

- gtk3: `TStatusBar` panels are not painted, the bar stays empty.
- gtk3: `TCanvas.RoundRect` draws with the wrong height.
- gtk3: `TStringGrid` with `Align = alClient` keeps the size of its content
  instead of filling the page.
- gtk3: an auto-sized `TButton` reports a smaller width than it draws, so a
  control placed to its right overlaps it (the example gives the button an
  explicit width).
- gtk3: about 80 `Gtk-CRITICAL … gtk_box_gadget_distribute` lines on stderr at
  startup.
- gtk2 and qt5: an auto-sized `TToggleBox` clips its caption (explicit width
  in the example).

Lazarus 5.0 makes gtk3 the default Linux widgetset; check whether these are
fixed there before filing anything upstream.

## Limitations

- The primary workflow assumes Docker is available locally.
- The example demonstrates Linux container builds; cross-target packaging is out
  of scope for this repository.

## Releases

The repository includes a GitHub Actions workflow at
`.github/workflows/release.yml`.

On a pushed tag matching `v*`, it:

- builds `linux/x86_64`
- builds `win64/x86_64`
- builds `linux/i386`
- builds `win32/i386`
- builds the stock example for the same four targets, plus `linux/x86_64` with
  the gtk3 and qt5 images (artifacts named
  `lazarus-build-station-example-stock-<target>`)
- archives each binary as a `.tar.gz`
- uploads the archives to the corresponding GitHub Release

That makes `v1.0.0` a good first validation tag for the release pipeline.
