{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  net = config.services."ashwalker-net";
in
{
  disabledModules = [ ];
  imports = [ inputs.ashwalker-net.nixosModules.default ];
  config = {
    services."ashwalker-net" = {
      enable = true;
      domain = "${config.networking.fqdn}";
    };
    services.nginx.virtualHosts."${net.domain}" = {
      enableACME = config.networking.domain != "local";
      addSSL = config.networking.domain != "local";
      default = true;
    };
  };
  meta = { };
}
