{ ... }:
{
  flake.nixosModules.sioyek =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      persist.home.directories = [
        ".local/share/sioyek"
      ];

      home-manager.users.${username} = {
        programs.sioyek = {
          enable = true;
          bindings = {
            "move_up" = "k";
            "move_down" = "j";
            "move_left" = "h";
            "move_right" = "l";
            "screen_down" = [
              "d"
              "<C-d>"
            ];
            "screen_up" = [
              "u"
              "<C-u>"
            ];
          };
        };
      };
    };
}
