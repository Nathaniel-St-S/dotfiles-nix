{ ... }:
{
  flake.nixosModules.nh =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      programs.nh = {
        enable = true;
        flake = "${config.users.users.${username}.home}/dotfiles";
        clean = {
          enable = true;
          extraArgs = "--keep-since 7d --keep 3";
        };
      };
    };
}
