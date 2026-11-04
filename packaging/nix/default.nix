{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  fontconfig,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tachyon";
  version = "0.7.2";

  src = fetchFromGitHub {
    owner = "Sifr-Dev";
    repo = "Tachyon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Wuxfw5q6JeNvCv4y6wH9Mk9BWueOoiekDfeBi3JzErQ=";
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
    description = "Cockpit-grade system fetch with a built-in configurator and distro logos";
    homepage = "https://github.com/Sifr-Dev/Tachyon";
    license = lib.licenses.mit;
    mainProgram = "tachyon";
    maintainers = with lib.maintainers; [ ];
    platforms = lib.platforms.linux;
  };
})
