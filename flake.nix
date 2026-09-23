{
  description = "Flake for the futo-notes packages";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs = {self, nixpkgs, ...}:
  let
    supportedSystems = ["x86_64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs supportedSystems (system: f system);
  in
  {
    overlays.default = final: prev: import ./overlay.nix {inherit final prev;};
    overlay = self.outputs.overlays.default;

    packages = forAllSystems (system: let
      pkgs = import nixpkgs {
        inherit system;
        overlays = [self.overlays.default];
      };
    in {
      inherit
        (pkgs)
        futo-notes
        futo-notes-bin
        ;
    }); 
  };
}
