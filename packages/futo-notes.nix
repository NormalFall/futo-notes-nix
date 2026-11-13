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
  version = "1.9.2";

  src = fetchgit {
    url = "https://gitlab.futo.org/futo-notes/futo-notes";
    rev = "refs/tags/v${version}";
    hash = "sha256-2+3pOefK0BWVunI8QSI1M/3V9161tEjJ+xGXXytE0ko=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit pname version src pnpm;
    fetcherVersion = 4;
    hash = "sha256-ZnVwJ5BZ8kxZEp9Jd4LOKr7Ic/qHoJngQtwOUFZkauE=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-LO690k1AESP7DfGyxWebop9WTSmqhQvvCmyyquqIc3s=";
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
    imagemagick
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "futo-notes";
      desktopName = "FUTO Notes";
      comment = "Offline-first Markdown notes";
      exec = "futo-notes %F";
      icon = "futo-notes";
      categories = [ "Office" ];
      mimeTypes = [ "text/markdown" ];
      keywords = [ "notes" "markdown" ];
      startupNotify = true;
      startupWMClass = "futo-notes-tauri";
      terminal = false;
      type = "Application";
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

    for size in 16 24 32 48 64 128 256 512; do
      dir=$out/share/icons/hicolor/''${size}x''${size}/apps
      mkdir -p "$dir"
      magick "$src/assets/images/icon.png" \
        -resize ''${size}x''${size} \
        -background none -gravity center \
        -extent ''${size}x''${size} \
        "$dir/futo-notes.png"
    done
    runHook postInstall
  '';
}
