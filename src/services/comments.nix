{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  com = config.services.comentario;
  domain = "comments.ashwalker.net";
in
{
  # imports = [ inputs.comentario.nixosModules.default ];
  # config = {
  #   nixpkgs.overlays = [ inputs.comentario.overlays.default ];
  #   age.secrets.comentario = {
  #     file = ./comments/secrets/comentario.age;
  #     owner = com.user;
  #     group = com.group;
  #   };
  #   services.comentario = {
  #     enable = true;
  #     settings = {
  #       PORT = 47320;
  #       BASE_URL = "https://${domain}";
  #       SECRETS_FILE = config.age.secrets.comentario.path;
  #     };
  #     virtualHost = {
  #       inherit domain;
  #       nginx = {
  #         enable = true;
  #       };
  #     };
  #   };
  #   services.nginx.virtualHosts.${com.virtualHost.domain} = {
  #     enableACME = true;
  #     forceSSL = true;
  #   };
  #   services.postgresql = {
  #     ensureDatabases = [ com.user ];
  #     ensureUsers = [
  #       {
  #         name = com.user;
  #         ensureDBOwnership = true;
  #         ensureClauses.login = true;
  #       }
  #     ];
  #   };
  # };
  meta = { };
}
