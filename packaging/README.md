# Distribution packaging

Source recipes for Tachyon 0.7.3. The AUR and Nix expressions are in this
directory; the remaining channel directories are kept for reference and are
summarised at the end.

Every recipe builds from the `v0.7.3` tag tarball, never from a branch archive.

| Item | Value |
|---|---|
| Release tarball | `https://github.com/Sifr-Dev/Tachyon/releases/download/v0.7.3/Tachyon-v0.7.3.tar.gz` |
| SHA256 | `25f5468862f7cdaaae8b3bb838114f542b212297736a1730d4d74985e623f8ff` |
| Archive root | `Tachyon-0.7.3` |

Upstream publishes the crate as `tachyon-fetch`; every recipe here builds a
package named `tachyon` and installs a binary named `tachyon`. The repository
keeps the capitalised name.

## Recipes and the crate

`packaging/` is development material. `Cargo.toml` excludes it from the crate
archive, so a published crate carries the source, both READMEs, the licence,
the changelog, the Arabic reference and the built-in art, and no recipes.

The rule that follows: recipes live outside the crate, and the hash a recipe
pins is the hash of the archive it builds from. The crate archive hash is fixed
by the source tree alone, so editing a recipe cannot change it or invalidate
the checksum that records it.

The AUR, Arch, Fedora, Gentoo and openSUSE recipes build from the release tag
tarball, whose hash is fixed when the tag is created. The Nix expression builds
from the published `.crate` through `fetchCrate` and pins that tarball's hash.
In both cases the hash can only be recorded after the archive exists, so a tag
never contains the checksum of the archive built from that same tag. The recipe
and hash checks therefore gate `main` and pull requests, and a tag build
produces and attaches the release artefacts.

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

- `version = "0.7.3"`.
- `src` is `fetchCrate` for `tachyon-fetch` 0.7.3 with `unpack = false`, so the
  fixed-output hash covers the published `.crate` tarball itself:
  `sha256-/j0TfOLwY/zvRkGK2HvOzYHkxampYd/Ub9Dj3GRrOaU=`. It is not a git tree
  hash and it does not depend on any file under `packaging/`.
- `cargoHash = "sha256-ej0YH1H/G4Ea83TE+H55XQl2d/orpML/0ihJva/lK9k="` covers
  the registry crates from `Cargo.lock`.
- `versionCheckHook` runs `tachyon --version` against `version` after install.

The expression is built on every push to `main` and pull request, which is the
gate that keeps the crate hash honest. The tag build does not run it: the tag
cannot record the hash of the crate built from the tag itself.

## Other channels

`debian/`, `fedora/`, `gentoo/` and `opensuse/` hold source recipes for those
distributions. Each one is blocked by the same `tachyon` name collision with the
ray tracer, and none has been submitted. They are updated together with the AUR
recipe on a release.

## Releasing a new version

1. Bump the crate version, the changelog and the version in every recipe.
2. Run the full gate locally: `cargo fmt -- --check`, `cargo clippy
   --all-targets -- -D warnings`, `cargo test --locked`, and `cargo package
   --locked` with a check that the archive contains no `packaging/` entry.
3. Commit, tag `vX.Y.Z`, and push the tag. The release workflow builds every
   artefact and creates the GitHub release with them attached.
4. Publish to crates.io from the tagged tree.
5. In a follow-up commit on `main`, download the published `.crate` and set
   `src.hash` in `nix/default.nix`, refresh `cargoHash`, and update the tag
   tarball checksum in `aur/PKGBUILD`, `arch/PKGBUILD` and `fedora/sources`.
   Regenerate both `.SRCINFO` files with `makepkg --printsrcinfo`.
6. Push `main` and confirm the recipe checks and the release dry run are green.
   Install the published crate once from a clean `CARGO_HOME`.
