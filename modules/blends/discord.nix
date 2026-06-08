_: {
  flake.nixosModules.discord =
    { config, pkgs, ... }:
    let
      username = config.my.username;
    in
    {

      my.allowedUnfreePackages = [ "discord" ];

      environment.systemPackages = with pkgs; [ discord ];

      home-manager.users.${username} = {
        home.persistence."/persist".directories = [
          ".config/discord"
        ];

        xdg.desktopEntries.discord = {
          name = "Discord";
          exec = "discord --enable-features=UseOzonePlatform,WaylandWindowDecorations,WebRTCPipeWireCapturer --ozone-platform=wayland %U";
          icon = "discord";
          terminal = false;
          type = "Application";
          categories = [
            "Network"
            "InstantMessaging"
          ];
          mimeType = [ "x-scheme-handler/discord" ];
        };
      };
    };
}
