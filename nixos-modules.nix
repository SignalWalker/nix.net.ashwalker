top@{ ... }:

{
  hermes-disko =
    {
      config,
      modulesPath,
      ...
    }:
    {
      imports = [
        ./hw/hermes.nix
        "${modulesPath}/installer/cd-dvd/installation-cd-minimal-new-kernel.nix"
      ];
      config = {
        boot.loader.grub = {
          efiSupport = true;
          efiInstallAsRemovable = true;
        };
        system.stateVersion = config.system.nixos.release;
        disko.devices.disk.main.imageSize = "4G";
      };
    };
  hermes = { lib, ... }: {
    imports = [ ./hw/hermes.nix ] ++ lib.listFilePaths ./src;
    config = {
      networking = {
        hostName = "ashwalker";
        domain = "net";
      };
      home-manager.users = top.config.flake.homeConfigurations;
    };
  };
}
