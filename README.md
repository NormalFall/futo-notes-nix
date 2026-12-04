# futo-notes-nix

Nix flake packaging [FUTO Notes](https://gitlab.futo.org/futo-notes/futo-notes). An
offline-first Markdown notes app.

It provides an overlay exposing two packages:

| Attribute        | Description                                                        |
| ---------------- | ------------------------------------------------------------------ |
| `futo-notes`     | Built from source (Rust + Tauri, pnpm frontend).                   |
| `futo-notes-bin` | Prebuilt binaries unpacked from the official `.deb` release.       |

Both install a binary named `futo-notes`, a desktop entry and hicolor icons.

## Usage via the overlay

Add the flake as an input:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    futo-notes-nix = {
      url = "github:NormalFall/futo-notes-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

### NixOS

```nix
{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.futo-notes-nix.overlays.default ];

  environment.systemPackages = [
    pkgs.futo-notes-bin
  ];
}
```

### home-manager

```nix
{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.futo-notes-nix.overlays.default ];

  home.packages = [ pkgs.futo-notes ];
}
```

### Any other nixpkgs instance

The overlay only takes `final` and `prev`, so it works anywhere an overlay is accepted:

```nix
let
  flake = builtins.getFlake "github:NormalFall/futo-notes-nix";
  pkgs = import flake.inputs.nixpkgs {
    system = "x86_64-linux";
    overlays = [ flake.overlays.default ];
  };
in
pkgs.mkShell {
  packages = [ pkgs.futo-notes ];
}
```

`flake.overlay` is an alias for `flake.overlays.default`.

## Usage without the overlay

The flake also exposes the packages directly:

```sh
nix run   github:NormalFall/futo-notes-nix#futo-notes-bin
nix shell github:NormalFall/futo-notes-nix#futo-notes
nix build github:NormalFall/futo-notes-nix#futo-notes
```

## Notes

- Only `x86_64-linux` is supported.
