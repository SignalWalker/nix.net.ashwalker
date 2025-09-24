inputs: top@{ ... }:

top.lib.mapAttrs (moduleName: module: top.lib.nixosSystem {
  system = null; # set in config.nixpkgs.hostPlatform
  specialArgs = {
    inherit inputs;
  };
  modules = [
    module
  ];
  lib = top.lib.extend (final: prev: {
    inherit (import "${inputs.homebase}/lib.nix") listFilePaths;
  });
}) top.config.flake.nixosModules
