{
  lib,
  stdenvNoCC,
  rust_1_100,
  fetchFromGitHub,
  bun,
  nodejs_26,
  writableTmpDirAsHomeHook,
  cmake,
  gitMinimal,
}:

rust_1_100.packages.stable.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ael";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "0xff-ai";
    repo = "ael";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0IR37Zt+51IN4rJK8VQtdYVilp21UiQvlxQtH3q+0x4=";
  };

  cargoHash = "sha256-wqRvoLGJZ+eBPj3reXNFfk547Idf4AMQSfIurq5By68=";

  node_modules = stdenvNoCC.mkDerivation {
    pname = "${finalAttrs.pname}-node_modules";
    inherit (finalAttrs) version src;

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

      cd ui
      export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
      bun install \
        --cpu="*" \
        --os="*" \
        --libc="*" \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/ui
      cp -R node_modules $out/ui/

      runHook postInstall
    '';

    dontFixup = true;
    outputHash = "sha256-HNgDOaPq+dugBQ+bF4jbtm991B/5ylhd8bIA8Edbm/w=";
    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
  };

  nativeBuildInputs = [
    bun
    nodejs_26
    cmake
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
    unset AWS_LC_SYS_USE_SYSTEM
    cp -R ${finalAttrs.node_modules}/ui/node_modules ui/
    patchShebangs ui/node_modules
    bun run --cwd ui build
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
