<p align="center"><img src="assets/brand/product.svg" alt="Tachyon" width="64" height="64"></p>

# Tachyon

```text
█████  ███   ████ █   █ █   █  ███  █   █
  █   █   █ █     █   █ █   █ █   █ ██  █
  █   █████ █     █████  ███  █   █ █ █ █
  █   █   █ █     █   █   █   █   █ █  ██
  █   █   █  ████ █   █   █    ███  █   █
```

<p align="right">
  <strong>English</strong> | <a href="README.ar.md">العربية</a>
</p>

**A cockpit-grade system fetch. One process, one pass, no shell-outs.**

[![Rust](https://img.shields.io/badge/RUST-2021-ffb86b?style=for-the-badge&logo=rust&logoColor=0b0d10&labelColor=1b1f27)](https://www.rust-lang.org/)
[![CI](https://github.com/Sifr-Dev/Tachyon/actions/workflows/ci.yml/badge.svg)](https://github.com/Sifr-Dev/Tachyon/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=1b1f27)](LICENSE)
[![Platform](https://img.shields.io/badge/LINUX-x86__64-58a6ff?style=for-the-badge&logo=linux&logoColor=0b0d10&labelColor=1b1f27)](#what-it-does-not-do)

## What it is

Tachyon reads the state of the machine directly from `/proc`, `/sys`, DMI tables
and hwmon, and opens NVML only when it is present. It composes one frame and
exits. Nothing is shelled out to `uname`, `df`, `ip`, `systemctl` or
`nvidia-smi`; there are no helper binaries, daemons, caches or network calls.

It is for anyone who wants the machine's state on one screen in a terminal,
with no runtime to install and no service to keep running.

## The frame

The output below is a real capture, run in a 74-column terminal:

```console
$ tachyon --demo --static --no-logo --plain --layout stack
TACHYON // FLIGHT DECK · SIM                              SOLITUDE · DARK
pilot@tuf-a15
─────────────────────────────────────────────────────────────────────────
▸ SYSTEM ────────────────────────────────────────────────────────────────
◈ OS          NixOS 26.11 (x86_64)
▲ Host        ASUS TUF Gaming A15
◆ Kernel      6.16.0
◷ Uptime      2h 41m
◇ Session     wayland
❯ Shell       fish 4.0.1
▤ Terminal    kitty
▦ Compositor  Umbriel (Wayland)
∿ Load        0.42 0.51 0.47
◆ CORE ──────────────────────────────────────────────────────────────────
▣ CPU        AMD Ryzen 7 (16)
▧ GPU        NVIDIA GeForce RTX 4060 Laptop GPU
◭ GPU util   37%
▥ VRAM       3.2 / 8.0 GiB (40%)
● Memory     4.6 / 15.0 GiB (31%)
⇄ Swap       0.0 / 8.0 GiB (0%)
▩ Disk (/)   214 GiB / 1.0 TiB (21%)
◰ Media      612 GiB / 1.4 TiB (43%)
◱ Code       18 GiB / 256 GiB (7%)
⊙ IP         10.0.0.42
⇉ Link       wlan0 · 866 Mb/s
≡ Processes  412
◆ POWER ─────────────────────────────────────────────────────────────────
▮ Battery         87% [Charging]
♡ Battery health  96%
△ CPU temp        58 °C
▽ GPU temp        52 °C

“Nature has introduced great variety into the landscape, but man has dis…
  -Rachel Carson
```

## Install

From crates.io:

```sh
cargo install tachyon-fetch
```

The package is `tachyon-fetch`; the installed binary is `tachyon`. Tachyon
needs a Linux host and Rust 1.88 or newer.

From the source tree:

```sh
git clone https://github.com/Sifr-Dev/Tachyon.git
cd Tachyon
cargo build --release
install -Dm755 target/release/tachyon ~/.local/bin/tachyon
```

Or let Cargo build it from the repository:

```sh
cargo install --git https://github.com/Sifr-Dev/Tachyon --locked
```

On Nix:

```sh
nix-build
./result/bin/tachyon
```

`default.nix` builds from the checkout with `Cargo.lock` and wraps the binary
with fontconfig.

## What it does not do

- It is not a monitor. Each invocation renders one snapshot of one host.
- It does not read any network state beyond the local link table, and it never
  makes a network call. There are no remote, cluster or service metrics.
- It does not shell out to system tools. GPU utilisation, VRAM and temperature
  come from NVML when the driver is present; without NVML those fields are
  absent rather than estimated.
- It does not run on macOS or Windows. The collection layer depends on
  `/proc`, `/sys`, DMI and hwmon.
- It does not emit a stable machine-readable format. The flag surface is
  documented below; the frame is text for humans.
- It does not keep a daemon or a cache. It writes a file only when the
  configurator saves one or rotation advances.
- It does not draw kitty images in terminals that lack the kitty graphics
  protocol. Text logos use braille and work without an image protocol.
- The instrument panel is still being refined; the collection layer is the
  stable part.

## Current capabilities

- **25 individually toggleable modules** across system, compute, storage,
  network, process and power. Proof: `src/main.rs`,
  `src/config.rs`, `tests/cli.rs::config_enabled_list_filters_modules`.
- **Direct `/proc`, `/sys`, DMI and hwmon collection; optional NVML via
  `dlopen`.** Missing GPU, battery or sensor surfaces degrade instead of
  failing the frame. Proof: `src/main.rs` collection paths; run
  `tachyon --demo --static --no-logo` for the synthetic path.
- **Two-column HUD and narrow-terminal stack layouts**, composed in memory and
  written once. Proof: `tachyon --layout hud` / `--layout stack`;
  `tests/cli.rs::non_tty_render_contains_no_escape_codes`.
- **Built-in configurator (`--tui`)** for modules, deck, glyphs, palette,
  thresholds and artwork, including a full-screen `P` preview.
  Proof: `src/tui/`, `tests/cli.rs::help_lists_usage`.
- **Six built-in palettes plus external TSV palettes**, with dark/light
  variants and a rotation set. Proof: `src/config.rs`;
  `tachyon --list-themes`; `tests/cli.rs::list_themes_reads_palette_table`.
- **Distro ASCII logos and custom drop-in art**, plus in-process text logos
  rendered from system fonts and kitty-protocol image logos.
  Proof: `src/ascii.rs`, `src/font.rs`;
  `tachyon --list-logos`; `tests/cli.rs::list_logos_covers_the_named_defaults`,
  `tests/cli.rs::font_listing_succeeds_without_fontconfig`.
- **Per-object glyphs** with pinned, random, off and auto modes, and a glyph
  pool. Proof: `src/config.rs`, `src/tui/`.
- **Deterministic seeded renders and artwork/palette rotation.**
  Proof: `tests/cli.rs::demo_render_is_deterministic_with_seed`,
  `tests/cli.rs::rotation_advances_across_runs`.
- **Image ingest inside the binary** (JPEG/PNG to PNG), with no ImageMagick.
  Proof: `tests/cli.rs::convert_photo_resizes_and_writes_png`;
  `tachyon --convert in.jpg out.png`.
- **No configuration written unless the configurator saves.** Proof:
  `src/config.rs`; render paths do not call the save path.

## Quick start

```sh
tachyon
tachyon --demo --static --no-logo   # synthetic values, no host reads
tachyon --tui                       # configurator
```

`tachyon --help` lists the full flag surface.

## Verification

Executed on 2026-08-27 on Linux x86-64 with Rust 1.100.0:

```sh
cargo fmt -- --check
cargo clippy --all-targets -- -D warnings
cargo test --locked
cargo build --release --locked
```

Observed: formatting and Clippy pass with warnings denied; **76 tests pass, 0
fail** (62 unit tests in `src/main.rs`, 14 CLI integration tests in
`tests/cli.rs`). The demo render was executed and produced a complete frame.

## Architecture

```text
src/main.rs      module registry, collection, layout and frame composition
src/config.rs    fetch.conf parsing, defaults, palette and glyph resolution
src/ascii.rs     built-in distro art and drop-in logo parsing
src/font.rs      fontconfig lookup, braille text logos, glyph browsing
src/rotate.rs    artwork/palette rotation cursors
src/tui/         configurator: input, view, rendering
tests/cli.rs     process-level CLI and deterministic render tests
logos/           ASCII art and its format documentation
packaging/       distribution recipes: AUR, Debian, Fedora, Gentoo, Nix, openSUSE
```

## Benchmarks

No performance or binary-size benchmark is published. The only measured
property in CI is that a full frame renders in a single process pass without
external helpers.

## Configuration

`~/.config/tachyon/fetch.conf`, or the paths selected by
`TACHYON_CONFIG`, `TACHYON_PALETTES`, `TACHYON_QUOTES`, `TACHYON_STATE`,
`TACHYON_ROTATION`, `TACHYON_LOGO` and `TACHYON_ALBUMS`.

```ini
enabled = os,host,kernel,uptime,session,cpu,memory,swap,disk_root,gpu_util,gpu_vram
glyph  = ◆
layout = hud
motion = reveal
theme  = Rose Pine
logo_mode = ascii
logo_art  = auto
logo_color = derive

[rotate]
art     = next
palette = next
every   = run
```

Every key is editable inside `--tui`; the file remains the authority. Palettes
are a twelve-column TSV (`name variant bg fg dim accent accent2 ok warn error
layout motion`), so an external theme module can extend or override the built-in
set. Comments and unknown keys survive a configurator save.

## Roadmap (NOT IMPLEMENTED)

- Additional platform backends.
- Historical sampling or trend display.
- A stable machine-readable output format.
- Automated visual regression captures across terminal emulators.

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/tachyon/">Tachyon</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## License

MIT; see [LICENSE](LICENSE). Bundled ASCII art carries its own notice in
`logos/LICENSE-fastfetch`.
