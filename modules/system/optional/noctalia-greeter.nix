_: {
  flake.modules.noctalia-greeter.system =
    { pkgs, ... }:
    {
      services = {
        seatd.enable = true;
        displayManager.noctalia-greeter = {
          enable = true;
          cursorTheme = {
            package = pkgs.bibata-cursors;
            name = "Bibata-Modern-Ice";
          };
          settings = {
            cursor.size = 24;
            keyboard.layout = "us";
            appearance = {
              hide_logo = true;
            };
          };
        };
      };
    };
}
