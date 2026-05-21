{ ... }:
{
  flake.nixosModules.nh =
    { config, ... }:
    {
      programs.nh = {
        enable = true;
        flake = config.my.flakePath;
        clean = {
          enable = true;
          extraArgs = "--keep-since 7d --keep 3";
        };
      };
    };
}
