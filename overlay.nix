{
  final,
  prev,
}:
with final.pkgs; rec {
  futo-notes = pkgs.callPackage ./packages/futo-notes.nix {};
  futo-notes-bin = pkgs.callPackage ./packages/futo-notes-bin.nix {};
}
