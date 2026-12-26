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
  lld,
  wasm-bindgen-cli,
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
  version = "2.0.9";

  src = fetchgit {
    url = "https://gitlab.futo.org/futo-notes/futo-notes";
    rev = "refs/tags/v${version}";
    hash = "sha256-6en8Sb4vwY0HqJa6PzRaG0hY5RpRMNSIRt3y9VhxQN0=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit pname version src pnpm;
    fetcherVersion = 4;
    hash = "sha256-hBNW0s7jUM8P500XCjpkEKAMEypTapHApypO51BY+Jg=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-c5WAO468QaRhwRqRFCbY5OMkOdMk5FaNy3AHUm+P4K8=";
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
    lld
    wasm-bindgen-cli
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

  postPatch = ''
    substituteInPlace scripts/lib/editor-wasm.mjs \
      --replace-fail "runIn(root, 'rustup', ['target', 'list', '--installed'], true)" "'wasm32-unknown-unknown'"
  '';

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
      magick "$src/apps/tauri/src-tauri/icons/128x128@2x.png" \
        -resize ''${size}x''${size} \
        -background none -gravity center \
        -extent ''${size}x''${size} \
        "$dir/futo-notes.png"
    done
    runHook postInstall
  '';
}
