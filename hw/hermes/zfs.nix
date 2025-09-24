{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
{
  options = { };
  disabledModules = [ ];
  imports = [
    inputs.sysbase.nixosModules.zfsRoot
  ];
  config = {
    # zfs-root.boot = {
    #   enable = true;
    #   standardDataSets = false;
    #   immutable = false;
    #   bootDevices = [
    #     "scsi-0QEMU_QEMU_HARDDISK_24508713"
    #   ];
    #   partitionScheme = {
    #     biosBoot = "-part1";
    #     efiBoot = "-part2";
    #     swap = "-part3";
    #     rootPool = "-part4";
    #   };
    # };
    # zfs-root.fileSystems.datasets = {
    #   "rpool" = "/";
    #   "rpool/home" = "/home";
    #   "rpool/nix" = "/nix";
    #   "rpool/var" = "/var";
    #   "rpool/seedbox" = "/var/lib/deluge/downloads";
    # };
    # boot.supportedFilesystems = [ "zfs" ];
    # networking.hostId = "fb3ab582";
    # boot.loader.grub.extraPrepareConfig = ''
    #   mkdir -p /boot/efis
    #   for i in  /boot/efis/*; do mount $i ; done
    #
    #   mkdir -p /boot/efi
    #   mount /boot/efi
    # '';
    # boot.loader.grub.extraInstallCommands = let
    #   mktemp = "${pkgs.coreutils}/bin/mktemp";
    #   cp = "${pkgs.coreutils}/bin/cp";
    #   rm = "${pkgs.coreutils}/bin/rm";
    # in ''
    #   ESP_MIRROR=$(${mktemp} -d)
    #   ${cp} -r /boot/efi/EFI $ESP_MIRROR
    #   for i in /boot/efis/*; do
    #    ${cp} -r $ESP_MIRROR/EFI $i
    #   done
    #   ${rm} -rf $ESP_MIRROR
    # '';
    # boot.loader.grub.devices = [
    #   "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_24508713"
    # ];
  };
  meta = { };
}
