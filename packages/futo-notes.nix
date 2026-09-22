{
  stdenv,
  fetchgit,
  fetchPnpmDeps,
  rustPlatform,
  pnpmConfigHook,
  wrapGAppsHook3,
  pnpm,
  nodejs,
  cargo,
  rustc,
  pkg-config,
  glibc,
  gtk3,
  webkitgtk_4_1,
}:
stdenv.mkDerivation rec {
  pname = "futo-notes";
  version = "1.8.0";

  src = fetchgit {
    url = "https://gitlab.futo.org/futo-notes/futo-notes";
    rev = "refs/tags/v${version}";
    hash = "sha256-oEwVoPNkdEV6qhGvvASyNe4IlW0UfhG3PH6EgmgTxak=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit pname version src pnpm;
    fetcherVersion = 4;
    hash = "sha256-fexx22WpprsRNjjZusz93cZ64FL/MH+H7wecnSmLCKk=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-A/pJG1K1cg/f4HrnCmM7rcjfOMDYHX6Nd+HWKqf2Phw=";
  };

  nativeBuildInputs = [
    pnpmConfigHook
    rustPlatform.cargoSetupHook
    wrapGAppsHook3

    pnpm
    nodejs
    cargo
    rustc
    pkg-config
    glibc
  ];

  buildInputs = [
    gtk3
    webkitgtk_4_1
  ];

  buildPhase = ''
    pnpm run build
    cargo build --release
  '';

  installPhase = ''
    mkdir -p $out/bin
    cp target/release/futo-notes-tauri $out/bin/${pname}
  '';
}
