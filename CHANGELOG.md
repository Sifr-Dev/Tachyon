# Changelog

All notable changes to Tachyon are recorded here. The format follows Keep a
Changelog, and versions follow Semantic Versioning.

## [0.7.3] - 2026-12-02

This is a packaging release. The binary and the rendered frame are unchanged
from 0.7.2.

### Fixed

- 0.7.2 installed and ran, but its tag build failed. The source archive
  contained `packaging/`, whose recipes pinned the archive's own checksum, and
  the Nix expression hashed the unpacked git tree that contained the
  expression. Both defects are removed here. The crate archive no longer
  carries `packaging/`, and the Nix expression fetches the published crate with
  `fetchCrate` and hashes that tarball instead of a source tree.
- The release workflow is separated from the recipe checks. A tag build
  produces and attaches the release artefacts. The recipe and hash consistency
  checks gate `main` and pull requests, because a tag cannot contain the hash of
  the crate built from that same tag.

### Changed

- CI builds every artefact the release attaches on `main`, so the release path
  runs before a tag exists.
- Distribution recipes are pinned to 0.7.3.

## [0.7.2] - 2026-12-02

### Changed

- Both READMEs lead with what Tachyon is, a real captured frame, the
  `cargo install tachyon-fetch` path and the work the tool deliberately does
  not do. The footer carries the Sifr mark and nothing else.
- The Arabic README carries the same order and the same limits as the English
  one, written independently rather than translated line by line.
- Distribution recipes for AUR, Arch, Debian, Fedora, Gentoo, Nix and openSUSE
  are pinned to 0.7.2 and the `tachyon-fetch` crate name.
- The packaging CI job checks the recipe paths that exist in the tree.

[0.7.3]: https://github.com/Sifr-Dev/Tachyon/releases/tag/v0.7.3
[0.7.2]: https://github.com/Sifr-Dev/Tachyon/releases/tag/v0.7.2
