# Distribution packaging

This directory holds the source-package recipes for Tachyon 0.7.1. Every recipe
builds from the immutable `v0.7.1` tag tarball, never from a branch archive.

Release tarball: `https://github.com/Sifr-Dev/Tachyon/archive/refs/tags/v0.7.1.tar.gz`
SHA256: `16640b0a4f31a5181b86444596d69af78d87d9593aab5f7c6f8c0fc5ab718868`
Archive root: `Tachyon-0.7.1` (GitHub names the root after the repository, which
is capitalised; the lowercase package name is normalised by the recipes that
need it).

The recipes pin `v0.7.1` because it is the newest published tag. That tag
predates the crate/environment-variable rename, which lives on `main` and ships
in the next tagged release; the recipes are already written for that release,
so only the version and checksum fields need bumping when it is tagged. The
package and binary were already `tachyon` at `v0.7.1`, so the recipes build and
install correctly against the current tag as well.

## Status per channel

Nothing below has been submitted, uploaded or accepted by any distribution.
Each row states what has actually been built and verified, and what still
blocks an external submission.

| Channel | File | Locally verified | External blocker |
|---|---|---|---|
| AUR (user repo) | `arch/PKGBUILD`, `arch/.SRCINFO`, `arch/LICENSE` | `makepkg` builds, package installs, binary runs | The name `tachyon` is taken by the official `extra/tachyon` package, so no AUR entry under this name is permissible |
| nixpkgs (PR) | `nixpkgs/package.nix` | Expression parses; pinned source hash re-verified against the tag tarball | Needs a maintainer-list entry and a PR; the attribute name `tachyon` is unclaimed in nixpkgs |
| openSUSE (devel project) | `opensuse/tachyon.spec`, `.changes`, `_service` | Spec reviewed against `cargo-packaging` macros; not built | Needs an openSUSE account, `osc mkpac`, a devel project, and a resolution for the existing `tachyon` ray tracer |
| Debian/Ubuntu | `debian/` | Not built: `dpkg-buildpackage` and `debhelper` are absent here | `src:tachyon` is already the ray tracer in the archive; see "Debian and Ubuntu" |
| Gentoo GURU | `gentoo/` | `gen-crates.py --check` passes (206 crates); ebuild syntax-checked | `media-gfx/tachyon` already exists; GURU forbids forking it under the same name |
| Fedora/COPR | `fedora/` | Not rebuilt here | Fedora already ships `tachyon` (the ray tracer) |

## The `tachyon` name conflict

The project, crate, binary and package are all named `tachyon`. On four
distributions that name is already taken by the Tachyon parallel ray tracer:

| Distribution | Existing package | Path it owns |
|---|---|---|
| Arch | `extra/tachyon` | `/usr/bin/tachyon` |
| Fedora | `tachyon` | `/usr/bin/tachyon` |
| openSUSE | `openSUSE:Factory/tachyon` | `%{_bindir}/tachyon` |
| Gentoo | `media-gfx/tachyon` | `/usr/bin/tachyon` |
| Debian | source `tachyon` (`tachyon-bin-nox`, `tachyon-bin-ogl`) | `/usr/bin/tachyon-nox`, `/usr/bin/tachyon-ogl` |

The recipes here do not rename anything to dodge that: they install
`/usr/bin/tachyon` and use the upstream name throughout, because a second name
would be an identity alias the project does not ship. Resolving the collision
is a distribution-side decision (a `Conflicts`/`Provides` pair, a rename by the
distro maintainers, or an exception granted in review) and has not been made.
Until one of those happens, the Arch, Fedora, openSUSE and Gentoo recipes
cannot be accepted.

## AUR

```
cd packaging/arch
makepkg --printsrcinfo > .SRCINFO   # regenerate after any PKGBUILD edit
makepkg -s                          # build + install the package
makepkg --install                   # install into the running system
```

Validated on this host (Arch, cargo 1.100.0): `makepkg --noconfirm` completed
and produced `tachyon-0.7.1-1-x86_64.pkg.tar.zst` containing `usr/bin/tachyon`
plus both licences. Extracting that package into a staged root and running
`tachyon --version` prints `tachyon 0.7.1`.

The build itself is unaffected by the name conflict; only the submission is.
`extra/tachyon` owns `/usr/bin/tachyon`, so a package with the same name cannot
be published.

`arch/LICENSE` is the 0BSD licence the AUR requires for the package sources;
it is separate from the project's MIT licence, which ships as
`/usr/share/licenses/tachyon/LICENSE`.

`.SRCINFO` is generated, never hand-edited, and CI enforces that it matches its
PKGBUILD. Check it with:

```
python3 packaging/arch/check-srcinfo.py
```

The check compares the PKGBUILD's fields against `.SRCINFO` without needing
`makepkg`, then runs `makepkg --printsrcinfo` and requires its output to match
the committed file byte for byte. Pass `--require-makepkg` to fail when
`makepkg` is unavailable instead of falling back to the field comparison; the
`aur-srcinfo` CI job runs exactly that inside `archlinux:latest`, as a
non-root user, because `makepkg` refuses to run as root. A missing or
space-indented `.SRCINFO` therefore fails CI rather than passing silently.

## nixpkgs

`nixpkgs/package.nix` is the file to submit as
`pkgs/by-name/ta/tachyon/package.nix`; it is not the same as the in-repo
`default.nix`, which builds from a checkout and uses `cargoLock`.

Before submitting:

1. The source `hash` is Nix's recursive hash of the unpacked tag tree, not the
   SHA256 of the `.tar.gz` file. The pinned value
   `sha256-ZcjI+xsaVa1chF40FGxW4N+L46w4u4ClI2BDcQvGqNo=` was re-verified with
   `nix-store --dump` over the extracted `v0.7.1` tree on 2026-11-29.
2. `cargoHash` is
   `sha256-pkSuVtVWv/LELCSzF/CEFZwvFCXnunVhfS8Usp4dAP8=`, obtained by
   running Nix's actual vendor derivation. Renaming the root crate does not
   change what `cargo vendor` emits (registry crates only), so the value is
   unchanged; it is not re-derivable on a host without a running `nix-daemon`.
3. Add an entry to `maintainers/maintainer-list.nix` and reference it from
   `meta.maintainers`; a package PR with an empty maintainer list is normally
   sent back.
4. The tested evaluation helper pins nixpkgs revision
   `2786a2a72088ecf32aea5b3ec52099e6a7cff78f`, with Rust 1.99.1.
   The older `nixos-25.05` snapshot provided Rust 1.86 and correctly failed
   the project's declared 1.88 MSRV.

A full build (62 unit tests, 14 CLI tests, version install check) previously
passed with Nix 2.36.0. It was not re-run after the rename because
`nix-daemon` is inactive on this host; `nix-instantiate --parse` succeeds for
all three Nix files. A PR still needs a commit message in the
`tachyon: init at 0.7.1` form and a filled-in PR template reporting the
platforms actually built. No submission or acceptance is claimed.

## openSUSE

`opensuse/tachyon.spec` targets the `cargo-packaging` macros
(`%cargo_build`, `%cargo_test`) and expects a `vendor.tar.zst` produced by the
`cargo_vendor` source service declared in `opensuse/_service`.

```
osc checkout home:<user>
osc mkpac home:<user>/tachyon
# add tachyon.spec, tachyon.changes, _service
osc service disabledrun          # produces the tarball and vendor.tar.zst
osc build openSUSE_Tumbleweed x86_64
osc submitrequest home:<user>/tachyon devel:openSUSE:Factory
```

openSUSE:Factory requires the package to live in a devel project first;
`home:` projects cannot feed Factory directly. The spec has not been built, and
`osc build` has not been run, because this host has no `osc` and no openSUSE
tree. Naming the package `tachyon` also collides with the existing ray tracer
in `openSUSE:Factory`.

## Debian and Ubuntu

The `debian/` tree is a conventional `3.0 (quilt)` source package. Build:

```
# from a copy of the tree at the tag, with debian/ overlaid
dpkg-buildpackage -us -uc -d
```

Three real gaps block an upload, and none can be fixed by editing these files:

1. **Name.** `src:tachyon` is already the ray tracer in the archive
   (`0.99~b6+dsx-16` in sid/forky). A source package cannot reuse that name, so
   the package needs either a rename coordinated with the ray tracer's
   maintainers or a `Provides`/`Conflicts` review. This tree no longer ships an
   alias, so it is blocked until that review happens.
2. **Toolchain.** `Cargo.toml` declares `rust-version = "1.88"`. Debian trixie
   ships rustc 1.85.1 and bookworm 1.63; sid has 1.99.1. Ubuntu 24.04 LTS
   ships rustc 1.75.0. Only Debian unstable currently satisfies the MSRV, so
   an upload to stable/Ubuntu LTS would fail to build as written.
3. **Vendoring.** Debian does not allow network access during a build. The
   `debian/rules` here calls `cargo build` directly, which will try to reach
   crates.io. An upload needs either a `debian/cargo_home` vendor tree or the
   `dh-cargo` machinery (`debian/cargo-checksum.json`, `librust-*-dev`
   dependencies). `fontdue` in particular is not in the Debian archive.

The correct next step is an ITP bug (WNPP) describing the package and the name
collision, followed by packaging work on a machine with `dpkg-buildpackage` and
a 1.88+ toolchain -- not an upload from these files. `debian/source/options`
excludes `target/`, `result/` and `.git` from the source tarball.

## Gentoo

```
python3 packaging/gentoo/gen-crates.py --check packaging/gentoo/tachyon-0.7.1.ebuild
```

prints `206 crates ok` on this host. The ebuild sets `RUST_MIN_VER="1.88"`
before `inherit cargo`, because the eclass reads that variable during inherit.

GURU requires `~arch` keywords (the ebuild uses `~amd64`) and expects new
packages to arrive as a pull request. A `Manifest` cannot be generated without
fetching all 206 crate distfiles, so that step belongs to a machine with the
Gentoo tree available. `media-gfx/tachyon` already ships the ray tracer, and
forking an existing package under the same name is prohibited, so this ebuild
is blocked until the two projects are reconciled in review.

## Fedora

`fedora/tachyon.spec` builds a `[profile.rpm]` target via
`cargo-rpm-profile.patch` and installs `target/rpm/tachyon` as
`%{_bindir}/tachyon`. It has not been rebuilt here (no `rpmbuild` on this
host), and Fedora already ships a `tachyon` package for the ray tracer.

## Releasing a new version

1. Tag `vX.Y.Z` and publish the GitHub release.
2. Compute `sha256sum` of the tag tarball.
3. Update the version and checksum here and in every recipe that pins them:
   `arch/PKGBUILD` (`pkgver`, `sha256sums`), `arch/.SRCINFO` (regenerate),
   `opensuse/tachyon.spec` (`Version`), `nixpkgs/package.nix`
   (`version`, `src.hash`, `cargoHash`), `debian/changelog`, and the Gentoo
   ebuild filename plus `CRATES`.
4. Rebuild and run the package on the target distribution before publishing.

## Runtime dependencies

- `fontconfig` for the glyph and font pickers (`fc-list`, `fc-match`).
- A UTF-8 terminal. Kitty graphics is used for the image logo when available;
  otherwise the ASCII or text logo is drawn.
- No daemon, no network access and no writable state is needed to render.
