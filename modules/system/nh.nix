{ config, ... }:
let
  username = config.my.username;
in
{
  flake.modules.nixos.nh =
    { config, ... }:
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
