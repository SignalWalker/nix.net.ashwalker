{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
in
{
  disabledModules = [ ];
  imports = [
    inputs.sysbase.nixosModules.btrfsRoot
  ];
  config = {
    system.btrfsRoot = {
      device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_24508713";
      swap = {
        size = "8G";
      };
    };
    disko.devices.disk.main.content.partitions = {
      boot = {
        label = "bios";
        size = "1M";
        type = "EF02";
        priority = 100;
      };
    };
  };
}
