top@{ ... }:

{
  hermes = { lib, ... }: {
    imports = [ ./hw/hermes.nix ] ++ lib.listFilePaths ./src;
    config = {
      networking = {
        hostName = "ashwalker";
        domain = "net";
      };
      home-manager.users = top.config.flake.homeConfigurations;
    };
  };
}
