# nix.net.ashwalker

## Fresh Install

1. `nix run github:nix-community/disko/latest --override-input nixpkgs 'flake:nixpkgs' -- --mode destroy,format,mount --flake github:signalwalker/nix.net.ashwalker#hermes`
2. `nixos-install --flake github:SignalWalker/nix.net.ashwalker#hermes`
