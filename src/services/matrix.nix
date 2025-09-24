{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
let
  matrix = config.signal.services.matrix;
  conduit = config.services.matrix-conduit;
in
{
  options =
    let
      inherit (lib) mkEnableOption mkOption types;
    in
    {
      signal.services.matrix = {
        enable = (mkEnableOption "matrix") // {
          default = false;
        };
        serverName = mkOption {
          type = types.str;
          readOnly = true;
          default = config.networking.fqdn;
        };
        hostName = mkOption {
          type = types.str;
          readOnly = true;
          default = "matrix.${matrix.serverName}";
        };
        wellKnownServer = mkOption {
          type = types.package;
          readOnly = true;
          default = pkgs.writeText "well-known-matrix-server" ''
            {
              "m.server": "${matrix.hostName}"
            }
          '';
        };
        wellKnownClient = mkOption {
          type = types.package;
          readOnly = true;
          default = pkgs.writeText "well-known-matrix-client" ''
            {
              "m.homeserver": {
                "base_url": "https://${matrix.hostName}"
              }
            }
          '';
        };
      };
    };
  config = lib.mkIf matrix.enable {
    services.matrix-conduit = {
      enable = true;
      package = inputs.conduit.packages.${pkgs.system}.default;
      settings.global = {
        server_name = matrix.serverName;
        allow_registration = false;
        database_backend = "rocksdb";
        # matrix_hostname = "matrix.${config.networking.fqdn}";
        # admin_email = "admin@matrix.${config.networking.fqdn}";
      };
    };
    networking.firewall.allowedTCPPorts = [
      80
      443
      8448
    ];
    networking.firewall.allowedUDPPorts = [
      80
      443
      8448
    ];
    services.nginx = {
      virtualHosts."${matrix.hostName}" = {
        forceSSL = true;
        enableACME = true;
        listen = [
          {
            addr = "0.0.0.0";
            port = 443;
            ssl = true;
          }
          {
            addr = "[::]";
            port = 443;
            ssl = true;
          }
          {
            addr = "0.0.0.0";
            port = 8448;
            ssl = true;
          }
          {
            addr = "[::]";
            port = 8448;
            ssl = true;
          }
        ];
        # locations."/" = {
        #   proxyPass = "http://backend_conduit$request_uri";
        #   proxyWebsockets = true;
        #   extraConfig = ''
        #     proxy_set_header Host $host;
        #     proxy_buffering off;
        #   '';
        # };
        locations."/_matrix/" = {
          proxyPass = "http://backend_conduit$request_uri";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header Host $host;
            proxy_buffering off;
          '';
        };
        extraConfig = ''
          merge_slashes off;
        '';
      };
      virtualHosts."${conduit.settings.global.server_name}" = {
        locations."=/.well-known/matrix/server" = {
          alias = matrix.wellKnownServer;
          extraConfig = ''
            default_type application/json;
          '';
        };
        locations."=/.well-known/matrix/client" = {
          alias = matrix.wellKnownClient;
          extraConfig = ''
            default_type application/json;
            add_header Access-Control-Allow-Origin "*";
          '';
        };
      };
      upstreams."backend_conduit" = {
        servers = {
          "localhost:${toString conduit.settings.global.port}" = { };
        };
      };
    };

    systemd.services.conduit = {
      serviceConfig = {
        CPUAccounting = true;
        CPUQuota = "100%";
        Restart = "on-failure";
        # MemoryAccounting = true;
        # MemoryHigh = "1G";
        # MemoryMax = "2G";
        # MemorySwapMax = "0";
      };
    };
  };
  meta = { };
}
