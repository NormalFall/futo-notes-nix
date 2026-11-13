{
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  copyDesktopItems,
  makeDesktopItem,
  gtk3,
  webkitgtk_4_1,
}:
let
  pname = "futo-notes";
  version = "1.9.2";
in stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://gitlab.futo.org/api/v4/projects/488/packages/generic/futo-notes/v${version}/futo-notes_${version}_amd64.deb";
    hash = "sha256-5Be1bNpRU//EGFZT5970TlqbGJpWXU02LcaZbRA0qHc=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
    copyDesktopItems
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "futo-notes";
      desktopName = "FUTO Notes";
      comment = "Offline-first Markdown notes";
      exec = "futo-notes %F";
      icon = "futo-notes-tauri";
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

  unpackPhase = ''
    dpkg-deb -x $src .
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp -av usr/bin/futo-notes-tauri $out/bin/${pname}

    mkdir -p $out/share/
    cp -av usr/share/icons $out/share/icons
    runHook postInstall
  '';
}
