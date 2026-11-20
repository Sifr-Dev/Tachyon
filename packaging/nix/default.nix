{
  lib,
  rustPlatform,
  fetchCrate,
  makeWrapper,
  fontconfig,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tachyon-fetch";
  version = "0.7.3";

  # The crate archive is the source of truth for the published package. It is
  # built with Cargo.toml excluding packaging/, so this hash never depends on a
  # file under packaging/ and a recipe edit cannot invalidate it. unpack = false
  # makes fetchCrate hash the .crate tarball itself, not a tree unpacked from it.
  src = fetchCrate {
    inherit (finalAttrs) pname version;
    unpack = false;
    hash = "sha256-/j0TfOLwY/zvRkGK2HvOzYHkxampYd/Ub9Dj3GRrOaU=";
  };

  cargoHash = "sha256-ej0YH1H/G4Ea83TE+H55XQl2d/orpML/0ihJva/lK9k=";

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    # The glyph and font pickers shell out to fc-list and fc-match.
    wrapProgram $out/bin/tachyon \
      --suffix PATH : ${lib.makeBinPath [ fontconfig ]}
  '';

  nativeCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "A cockpit-grade system fetch with a built-in configurator and distro logos";
    homepage = "https://github.com/Sifr-Dev/Tachyon";
    license = lib.licenses.mit;
    mainProgram = "tachyon";
    maintainers = with lib.maintainers; [ ];
    platforms = lib.platforms.linux;
  };
})
