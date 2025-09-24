{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  disabledModules = [ ];
  imports = [ inputs.sysbase.nixosModules.default ] ++ (lib.listFilePaths ./system);
  config = {

  };
  meta = { };
}
