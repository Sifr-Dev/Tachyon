# Distribution packaging

Source recipes for Tachyon 0.7.1. The AUR and Nix expressions are in this
directory; the remaining channel directories are kept for reference and are
summarised at the end.

Every recipe builds from the `v0.7.1` tag tarball, never from a branch archive.

| Item | Value |
|---|---|
| Release tarball | `https://github.com/Sifr-Dev/Tachyon/archive/refs/tags/v0.7.1.tar.gz` |
| SHA256 | `16640b0a4f31a5181b86444596d69af78d87d9593aab5f7c6f8c0fc5ab718868` |
| Archive root | `Tachyon-0.7.1` |

The tag tarball is the source for every distribution recipe, and the crate on
crates.io is published from the same tag. The package and binary in the
recipes are named `tachyon`; the repository keeps the capitalised name.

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

- `version = "0.7.1"`.
- `src.hash` is the recursive Nix hash of the unpacked tag tree:
  `sha256-ZcjI+xsaVa1chF40FGxW4N+L46w4u4ClI2BDcQvGqNo=`. It is not the SHA256
  of the `.tar.gz`.
- `cargoHash = "sha256-pkSuVtVWv/LELCSzF/CEFZwvFCXnunVhfS8Usp4dAP8="` covers the
  registry crates from `Cargo.lock`.
- `versionCheckHook` runs `tachyon --version` against `version` after install.

The expression was built with Nix 2.36.0 against `nixos-unstable` (Rust 1.99.1)
on 2026-12-02: cargo checks, the full test suite and the install check passed.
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
3. Update `pkgver` and `sha256sums` in `aur/PKGBUILD`, then regenerate
   `aur/.SRCINFO` with `makepkg --printsrcinfo`.
4. Update `version` in `nix/default.nix`, then refresh `src.hash` (recursive
   tree hash) and `cargoHash` (vendor hash), because both change with the
   source.
5. Update the same version in the other channel recipes, then rebuild the AUR
   and Nix packages before publishing.
