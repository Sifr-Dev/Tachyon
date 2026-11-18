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
  # file under packaging/ and a recipe edit cannot invalidate it.
  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-nWnj6soZi7aLJ3GS+O+vmZRFclEEX67vtAe4v8IXWSY=";
  };

  cargoHash = "sha256-xPXckwEt4/wZ0dub4NoUIF2w1MT+v7sYu+6blWBBqRM=";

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
