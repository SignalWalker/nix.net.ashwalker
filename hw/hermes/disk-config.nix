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
    inputs.disko.nixosModules.disko
  ];
  config =
    let
      disko = config.disko;
      partitions = disko.devices.disk.main.content.partitions;
      luks = partitions.luks;
      subvols = luks.content.content.subvolumes;
      mapper = luks.content.name;
      luksDevice = "/dev/mapper/${mapper}";
      # HACK :: this is literally just so that the treesitter parser doesn't get mad at me (note the escaped quotes)
      luksDeviceShell = "\"${luksDevice}\"";
    in
    {
      environment = {
        defaultPersistMountpoint = subvols."/persist".mountpoint;
      };
      # disable CoW on system journal
      systemd.tmpfiles.settings = {
        "10-var-log-journal" = {
          "/var/log/journal" = {
            "h".argument = "C";
          };
        };
      };
      fileSystems = {
        ${subvols."/persist".mountpoint}.neededForBoot = true;
        ${subvols."/var/log".mountpoint}.neededForBoot = true;
      };
      boot.resumeDevice = luksDevice;
      boot.initrd = {
        systemd = {
          # NOTE :: from https://www.notashelf.dev/posts/impermanence
          services."rollback-root" =
            let
              maxRootAge = 14; # days
            in
            {
              description = "Rollback BTRFS root subvolume to a pristine state";
              wantedBy = [ "initrd.target" ];
              after = [ "cryptsetup.target" ];
              before = [ "sysroot.mount" ];
              unitConfig.DefaultDependencies = "no";
              serviceConfig.Type = "oneshot";
              script = ''
                set -eux

                echo "Restoring /root-blank snapshot..."

                if [[ ! -e ${luksDeviceShell} ]]; then
                  echo "Could not find " ${luksDeviceShell}
                  exit 1
                fi

                # make the mount dir...
                mntpoint=$(mktemp -d)
                subvol_abs_path="$mntpoint/root"
                snapshot_abs_path="$mntpoint/root-blank"
                archive_abs_path="$mntpoint/root-archive"

                # We first mount the BTRFS root to $mntpoint
                # so we can manipulate btrfs subvolumes.
                mount -t btrfs -o subvol=/ ${luksDeviceShell} "$mntpoint"
                trap 'umount "$mntpoint" && rm -d "$mntpoint"' EXIT

                if [[ ! -e "$archive_abs_path" ]]; then
                  echo "Could not find root archive at $archive_abs_path"
                  exit 1
                fi

                if [[ ! -e "$snapshot_abs_path" ]]; then
                  echo "Could not find blank root snapshot at $snapshot_abs_path"
                  exit 1
                fi

                echo "$(date -Iseconds)" > "$archive_abs_path/last-boot-time"

                # move old root to archive...
                if [[ -e "$subvol_abs_path" ]]; then
                  timestamp=$(date --date="@$(stat -c %Y "$subvol_abs_path")" -Iseconds)
                  mv "$subvol_abs_path" "$archive_abs_path/$timestamp"
                fi

                # delete a subvolume and its descendents
                delete_subvolume_recursively() {
                  IFS=$'\n'
                  for subvolume in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
                    delete_subvolume_recursively "$mntpoint/$subvolume"
                  done
                  btrfs subvolume delete "$1"
                }

                # delete roots older than maxRootAge
                for subvolume in $(find "$archive_abs_path/" -maxdepth 1 -mtime +${builtins.toString maxRootAge}); do
                  delete_subvolume_recursively "$subvolume"
                done

                # make a new root from the blank snapshot
                btrfs subvolume snapshot "$snapshot_abs_path" "$subvol_abs_path"
              '';
            };
        };
      };
      disko.devices = {
        nodev = {
          "/tmp" = {
            fsType = "tmpfs";
            mountOptions = [
              "size=50%"
            ];
          };
        };
        disk = {
          main = {
            type = "disk";
            device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_24508713";
            content = {
              type = "gpt";
              partitions = {
                ESP = {
                  label = "boot";
                  type = "EF00";
                  size = "512M";
                  priority = 0;
                  content = {
                    type = "filesystem";
                    format = "vfat";
                    mountpoint = "/boot";
                    mountOptions = [ "umask=0077" ];
                  };
                };
                luks = {
                  size = "100%";
                  label = "luks";
                  priority = 1;
                  content = {
                    type = "luks";
                    name = "crypt-main";
                    settings = {
                      allowDiscards = true;
                      # NOTE :: workqueue decreases performance on SSDs https://blog.cloudflare.com/speeding-up-linux-disk-encryption/
                      bypassWorkqueues = true;
                    };
                    content =
                      let
                        rootName = "/root";
                        blankName = "${rootName}-blank";
                        # HACK :: these are just so the treesitter parser doesn't get mad at me (note the escaped quotes)
                        subvolAbsPath = "\"$mntpoint/${rootName}\"";
                        snapshotAbsPath = "\"$mntpoint/${blankName}\"";
                      in
                      {
                        type = "btrfs";
                        extraArgs = [ "-f" ];
                        postCreateHook = ''
                          (
                            echo "Snapshot /root as /root-blank..."
                            mntpoint=$(mktemp -d)
                            mount ${luksDeviceShell} "$mntpoint" -o subvol=/
                            trap 'umount "$mntpoint" && rm -d "$mntpoint"' EXIT
                            subvol_abs_path=${subvolAbsPath}
                            snapshot_abs_path=${snapshotAbsPath}

                            if btrfs subvolume show "$subvol_abs_path" > /dev/null 2>&1; then
                              btrfs subvolume snapshot -r "$subvol_abs_path" "$snapshot_abs_path"
                            else
                              echo ERROR: could not subvolume show "$subvol_abs_path" and therefore could not make "$snapshot_abs_path" snapshot
                              exit 1
                            fi
                          )
                        '';
                        subvolumes =
                          let
                            mntDefaults = [
                              "defaults"
                              "compress=zstd"
                              "noatime"
                            ];
                          in
                          {
                            ${rootName} = {
                              mountpoint = "/";
                              mountOptions = mntDefaults;
                            };
                            "/root-archive" = {
                              mountpoint = "/.root-archive";
                              mountOptions = mntDefaults;
                            };
                            "/nix" = {
                              mountpoint = "/nix";
                              mountOptions = mntDefaults;
                            };
                            "/gnu" = {
                              mountpoint = "/gnu";
                              mountOptions = mntDefaults;
                            };
                            "/swap" = {
                              mountpoint = "/.swapvol";
                              swap = {
                                swapfile.size = if disko.testMode then "64M" else "8G";
                              };
                            };
                            "/home" = {
                              mountpoint = "/home";
                              mountOptions = mntDefaults;
                            };
                            "/var/log" = {
                              mountpoint = "/var/log";
                              mountOptions = mntDefaults;
                            };
                            "/persist" = {
                              mountpoint = "/persist";
                              mountOptions = mntDefaults;
                            };
                          };
                      };
                  };
                };
              };
            };
          };
        };
      };
    };
  meta = { };
}
