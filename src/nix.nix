{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  options = { };
  disabledModules = [ ];
  imports = [
    # inputs.lix-module.nixosModules.default
    inputs.agenix.nixosModules.age
  ];
  config = {
    signal.machines.terra.nix.build.enable = lib.mkForce false;

    nixpkgs.overlays = [
      inputs.agenix.overlays.default
      (final: prev: {
        inherit (prev.lixPackageSets.stable)
          nixpkgs-review
          nix-eval-jobs
          nix-fast-build
          colmena
          ;
      })
    ];
    nix = {
      package = pkgs.lixPackageSets.stable.lix;
      gc = {
        automatic = true;
        dates = "weekly";
      };
    };

    programs.command-not-found.enable = false; # doesn't work in a pure-flake system
  };
  meta = { };
}
