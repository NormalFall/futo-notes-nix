{
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  gtk3,
  webkitgtk_4_1,
}:
let
  pname = "futo-notes";
  version = "1.8.0";
in stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://gitlab.futo.org/api/v4/projects/488/packages/generic/futo-notes/v${version}/futo-notes_${version}_amd64.deb";
    hash = "sha256-tfblLHcPBZYsOjD/1eNNhv7Z7l2GRwD948dTEAcL2Xk=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    webkitgtk_4_1
  ];

  unpackPhase = ''
    dpkg-deb -x $src .
  '';

  installPhase = ''
    mkdir -p $out/bin
    cp -av usr/bin/futo-notes-tauri $out/bin/${pname}

    mkdir -p $out/usr/share
    cp -av usr/share/applications $out/usr/share/applications
    cp -av usr/share/icons $out/usr/share/icons
  '';
}
