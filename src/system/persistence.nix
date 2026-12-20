{
  inputs,
  config,
  lib,
  ...
}:
{
  imports = [
    inputs.sysbase.nixosModules.impermanence
  ];
  config =
    let
      env = config.environment;
      defaultMnt = env.defaultPersistMountpoint;
    in
    {
      environment.persistence = {
        ${defaultMnt} = {
          directories = [
          ];
          files = [
          ];
        };
      };
    };
  meta = { };
}
