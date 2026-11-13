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
  copyDesktopItems,
  makeDesktopItem,
  imagemagick,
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
    copyDesktopItems

    pnpm
    nodejs
    cargo
    rustc
    pkg-config
    glibc
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "futo-notes-tauri";
      desktopName = "FUTO Notes";
      exec = "futo-notes-tauri %F";
      icon = "futo-notes-tauri";
      startupWMClass = "futo-notes-tauri";
      noDisplay = true;
    })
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
    runHook preInstall
    install -Dm755 target/release/futo-notes-tauri $out/bin/${pname}

    install -Dm644 $src/assets/images/icon.png $out/share/icons/hicolor/256x256/apps/icon.png
    runHook postInstall
  '';
}
