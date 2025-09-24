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
    inputs.lix-module.nixosModules.default
    inputs.agenix.nixosModules.age
  ];
  config = {
    signal.machines.terra.nix.build.enable = lib.mkForce false;
    nix = {
      gc = {
        automatic = true;
        dates = "weekly";
      };
    };
    programs.command-not-found.enable = false; # doesn't work in a pure-flake system
    nixpkgs.overlays = [ inputs.agenix.overlays.default ];
  };
  meta = { };
}
