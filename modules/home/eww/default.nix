{ inputs, config, ... }:
let
  username = config.my.username;
in
{
  flake.modules.nixos.weather =
    { ... }:
    {
      age.secrets.weather = {
        file = "${inputs.secrets}/weather.age";
        owner = username;
      };
    };
  flake.modules.homeManager.eww =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        eww
      ];

      xdg.configFile = {
        "eww/eww.yuck".source = ./eww.yuck;
        "eww/eww.css".source = ./eww.css;
        "eww/bar" = {
          source = ./bar;
          recursive = true;
        };
        "eww/dashboard" = {
          source = ./dashboard;
          recursive = true;
        };
        "eww/launcher" = {
          source = ./launcher;
          recursive = true;
        };
        "eww/assets" = {
          source = ./assets;
          recursive = true;
        };
        "eww/notifications" = {
          source = ./notifications;
          recursive = true;
        };
        "eww/notes" = {
          source = ./notes;
          recursive = true;
        };
      };
    };
}
