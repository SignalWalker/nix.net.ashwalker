{
  config,
  pkgs,
  lib,
  modulesPath,
  ...
}:
{
  imports = (lib.listFilePaths ./hermes) ++ [
    (modulesPath + "/profiles/qemu-guest.nix")
  ];
  config = {
    boot.initrd.availableKernelModules = [
      "ahci"
      "xhci_pci"
      "virtio_pci"
      "sd_mod"
      "sr_mod"
    ];
    boot.initrd.kernelModules = [ ];
    boot.kernelModules = [ ];
    boot.extraModulePackages = [ ];
    boot.loader.grub = {
      device = "nodev"; # ???
    };

    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    nixpkgs.hostPlatform = "x86_64-linux";
  };
  meta = { };
}
