_: {
  flake.modules.noctalia-greeter.system =
    { pkgs, ... }:
    {
      services = {
        accounts-daemon.enable = true;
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
      my.persistence.directories = [
        {
          directory = "/var/lib/noctalia-greeter";
          user = "greeter";
          group = "greeter";
          mode = "0750";
        }
        "/var/lib/AccountsService"
      ];
    };
}
