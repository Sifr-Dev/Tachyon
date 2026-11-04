# Distribution packaging

Source recipes for Tachyon 0.7.2. The AUR and Nix expressions are in this
directory; the remaining channel directories are kept for reference and are
summarised at the end.

Every recipe builds from the `v0.7.2` tag tarball, never from a branch archive.

| Item | Value |
|---|---|
| Release tarball | `https://github.com/Sifr-Dev/Tachyon/archive/refs/tags/v0.7.2.tar.gz` |
| SHA256 | `d89de368220a19ad7eed89a28a99c95a682481879c605cc413fc327e6ec67228` |
| Archive root | `Tachyon-0.7.2` |

The tag tarball is the source for every distribution recipe, and the crate on
crates.io is published from the same tag. Upstream publishes the crate as
`tachyon-fetch`; every recipe here builds a package named `tachyon` and
installs a binary named `tachyon`. The repository keeps the capitalised name.

## AUR

Files: `aur/PKGBUILD`, `aur/.SRCINFO`, `aur/LICENSE` (the 0BSD licence the AUR
requires for package sources, separate from the project MIT licence that
installs to `/usr/share/licenses/tachyon/LICENSE`).

From `packaging/aur`:

```
makepkg --printsrcinfo > .SRCINFO   # after any PKGBUILD edit
makepkg -f                          # build
makepkg -si                         # build and install
```

`aur/check-srcinfo.py` compares the PKGBUILD with the committed `.SRCINFO`
without needing `makepkg`, then runs `makepkg --printsrcinfo` and requires a
byte-for-byte match. Pass `--require-makepkg` in CI so a missing `makepkg` is a
failure instead of a skipped check.

`arch/` is the copy CI builds in a clean container: it pins `x86_64` only and
forces the stable Rust toolchain. Keep it in step with `aur/`.

The 0.7.2 recipe was built with `makepkg` 7.1.0: the source checksum verified,
the release build succeeded and the 76 tests in `check()` passed.

The recipe installs `/usr/bin/tachyon` and runs the test suite in `check()`.
`depends` are `gcc-libs` and `fontconfig`; the glyph and font pickers call
`fc-list` and `fc-match` at runtime. `arch` covers `x86_64` and `aarch64`; the
crate has no architecture-specific code.

The name `tachyon` is owned in Arch by `extra/tachyon`, the parallel ray tracer,
which also installs `/usr/bin/tachyon`. A package under this name cannot be
published to the AUR until that collision is resolved upstream or by the
distribution. The recipe is not submitted.

## Nix

Files: `nix/default.nix`, `nix/eval.nix`. `default.nix` is written in the
`nixpkgs` `callPackage` form, so it can be submitted as
`pkgs/by-name/ta/tachyon/package.nix`; `eval.nix` calls it against a pinned
`nixpkgs` revision for local builds. The repository root `default.nix` is the
separate checkout build that CI runs with `nix-build`.

```
nix-build -E 'with import <nixpkgs> {}; callPackage ./packaging/nix/default.nix {}'
./result/bin/tachyon --version
```

Values to keep aligned:

- `version = "0.7.2"`.
- `src.hash` is the recursive Nix hash of the unpacked tag tree:
  `sha256-Wuxfw5q6JeNvCv4y6wH9Mk9BWueOoiekDfeBi3JzErQ=`. It is not the SHA256
  of the `.tar.gz`.
- `cargoHash = "sha256-xPXckwEt4/wZ0dub4NoUIF2w1MT+v7sYu+6blWBBqRM="` covers the
  registry crates from `Cargo.lock`.
- `versionCheckHook` runs `tachyon --version` against `version` after install.

The 0.7.2 expression was built with Nix 2.36.0 against `nixos-unstable` (Rust
1.99.1) on 2026-08-27: the fetch, the vendored crates, the build and the
`versionCheckHook` install check passed with `tachyon 0.7.2`.
A `nixpkgs` pull request still needs a `maintainers/maintainer-list.nix` entry
referenced from `meta.maintainers`.

## Other channels

`debian/`, `fedora/`, `gentoo/` and `opensuse/` hold source recipes for those
distributions. Each one is blocked by the same `tachyon` name collision with the
ray tracer, and none has been submitted. They are updated together with the AUR
recipe on a release.

## Releasing a new version

1. Tag `vX.Y.Z` and publish the GitHub release.
2. Run `sha256sum` on the tag tarball.
3. Update `pkgver` and `sha256sums` in `aur/PKGBUILD` and `arch/PKGBUILD`,
   then regenerate both `.SRCINFO` files with `makepkg --printsrcinfo`.
4. Update `version` in `nix/default.nix`, then refresh `src.hash` (recursive
   tree hash) and `cargoHash` (vendor hash), because both change with the
   source.
5. Update the same version in the other channel recipes, then rebuild the AUR
   and Nix packages before publishing.
