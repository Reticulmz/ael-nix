{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  nodejs_24,
  pnpm_10,
  pnpmConfigHook,
  gitMinimal,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ael";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "0xff-ai";
    repo = "ael";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sWM5HVp9iU2LoEFUcaTLOvTOWHl8wRG24utf+P7LspA=";
  };

  cargoHash = "sha256-xc/57CDZCYX9XDruczJGURj9HwybID78aaDoP69Q0dc=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_10;
    sourceRoot = "${finalAttrs.src.name}/ui";
    fetcherVersion = 5;
    hash = "sha256-Y++0YUIODZal6df9oCnoAHPsrNBYi6CPZJFwfB/goMY=";
  };
  pnpmRoot = "ui";

  nativeBuildInputs = [
    nodejs_24
    pnpm_10
    pnpmConfigHook
  ];
  nativeCheckInputs = [ gitMinimal ];

  cargoBuildFlags = [
    "--bin"
    "ael"
  ];
  cargoTestFlags = [
    "--workspace"
    "--lib"
  ];

  env.AEL_NO_DAEMON = "1";

  preBuild = ''
    pnpm --dir ui --config.manage-package-manager-versions=false build
    test -s ui/dist/index.html
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/ael" --version)" = "ael ${finalAttrs.version}"
    "$out/bin/ael" --help > /dev/null
    "$out/bin/ael" doc overview > /dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "Verify repository specifications against source code";
    homepage = "https://github.com/0xff-ai/ael";
    license = lib.licenses.asl20;
    mainProgram = "ael";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
