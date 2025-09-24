{
  config,
  inputs,
  lib,
  ...
}:
let
  fqdn = "mail.${config.networking.fqdn}";
in
{
  imports = [
    inputs.simple-nixos-mailserver.nixosModules.mailserver
  ];
  config = lib.mkIf false {
    age.secrets.mailPasswordAsh = {
      file = ./mail/mailPasswordAsh.age;
    };
    age.secrets.mailPasswordDaemon = {
      file = ./mail/mailPasswordDaemon.age;
    };

    # from `simple-nixos-mailserver`
    mailserver = {
      enable = true;

      # stateVersion = 3;

      inherit fqdn;
      sendingFqdn = config.networking.fqdn;

      certificateScheme = "acme-nginx";

      domains = [ config.networking.fqdn ];

      # localDnsResolver = false;

      enableImap = true;
      enableImapSsl = true;
      enableSubmission = true;
      enableSubmissionSsl = true;

      enableManageSieve = true;

      indexDir = "/var/cache/dovecot/indices";
      fullTextSearch = {
        enable = false;
        autoIndex = true;
      };

      monitoring = {
        enable = true;
        alertAddress = "ashurstwalker@gmail.com";
      };

      loginAccounts = {
        "ash@${config.networking.fqdn}" = {
          hashedPasswordFile = config.age.secrets.mailPasswordAsh.path;
          aliases = [
            "postmaster@${config.networking.fqdn}"
            "abuse@${config.networking.fqdn}"
            "admin@${config.networking.fqdn}"
          ];
        };
        "daemon@${config.networking.fqdn}" = {
          hashedPasswordFile = config.age.secrets.mailPasswordDaemon.path;
        };
      };
    };
  };
  meta = { };
}
