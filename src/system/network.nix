{
  config,
  pkgs,
  lib,
  ...
}:
let
  std = pkgs.lib;
  wg = config.networking.wireguard;
in
{
  options = {
    networking.wireguard.tunneledUsers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
    };
  };
  disabledModules = [ ];
  imports = lib.listFilePaths ./network;
  config = {
    networking.wireless.iwd.enable = false;

    networking.wireguard.networks."wg-signal" = {
      privateKeyFile = "/var/lib/wireguard/wg-signal.sign";
    };

    signal.machine.signalName = "hermes";

    systemd.tmpfiles.settings = {
      "10-wg-signal" = {
        ${wg.networks."wg-signal".privateKeyFile} = {
          "z" = {
            mode = "0400";
            user = "systemd-network";
            group = "systemd-network";
          };
        };
      };
      "10-wg-torrent" = {
        ${wg.tunnels."wg-torrent".privateKeyFile} = {
          "z" = {
            mode = "0400";
            user = "systemd-network";
            group = "systemd-network";
          };
        };
        ${wg.tunnels."wg-torrent".peer.presharedKeyFile} = {
          "z" = {
            mode = "0400";
            user = "systemd-network";
            group = "systemd-network";
          };
        };
      };
    };

    systemd.network.networks = {
      "wlan".enable = false;
      "eth" = {
        addresses = [
          {
            Address = "5.161.136.2/32";
          }
          {
            Address = "2a01:4ff:f0:b30::1/64";
          }
        ];
        networkConfig = {
          DHCP = "no";
          MulticastDNS = "no";
          DNS = [
            "185.12.64.1"
            "185.12.64.2"
            "2a01:4ff:ff00::add:1"
            "2a01:4ff:ff00::add:2"
          ];
        };
        routes = [
          {
            Gateway = "172.31.1.1";
          }
          {
            Gateway = "fe80::1";
          }
        ];
      };
    };

    networking.wireguard.tunnels."wg-torrent" =
      let
        table = 47107;
      in
      {
        enable = true;
        addresses = [
          "10.167.26.8"
          "fd7d:76ee:e68f:a993:b560:c12b:27ba:5557"
        ];
        privateKeyFile = "/var/lib/wireguard/wg-torrent.sign";
        dns = [
          "10.128.0.1"
          "fd7d:76ee:e68f:a993::1"
        ];
        inherit table;
        port = table;
        priority = 20;
        mtu = 1320;
        peer = {
          publicKey = "PyLCXAQT8KkM4T+dUsOQfn+Ub3pGxfGlxkIApuig+hk=";
          presharedKeyFile = "/var/lib/wireguard/wg-torrent.psk";
          endpoint = "198.44.136.254:47107";
          allowedIps = [
            "0.0.0.0/0"
            "::/0"
          ];
        };
        activationPolicy = "up";
        routingPolicyRules = lib.foldl' (
          acc: user:
          acc
          ++ [
            {
              User = user;
              Table = table;
              Priority = 10;
              Family = "both";
            }
            {
              Table = "main";
              User = user;
              Priority = 9;
              SuppressPrefixLength = 0;
              Family = "both";
            }
            # exempt local addresses
            {
              To = "127.0.0.0/8";
              User = user;
              Priority = 6;
            }
            {
              To = "172.24.86.0/24";
              User = user;
              Priority = 6;
            }
            {
              To = "fd24:fad3:8246::0/48";
              User = user;
              Priority = 6;
            }
          ]
        ) [ ] (config.networking.wireguard.tunneledUsers);
      };

  };
  meta = { };
}
