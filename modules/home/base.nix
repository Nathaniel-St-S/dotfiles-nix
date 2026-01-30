{
  lib,
  config,
  ...
}:
let
  username = config.my.username;
  homeDirectory = config.my.homeDirectory;
  stateVersion = config.my.stateVersion;
in
{
  flake.modules.homeManager.base = {
    home = {
      username = username;
      homeDirectory = lib.mkForce homeDirectory;
      stateVersion = stateVersion;
    };
    programs.home-manager.enable = true;
  };
}
