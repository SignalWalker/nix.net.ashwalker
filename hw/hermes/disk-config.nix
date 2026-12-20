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
  };
}
