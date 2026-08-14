_: {
  flake.modules.games = {
    system =
      { config, pkgs, ... }:
      let
        username = config.my.username;
      in
      {
        programs = {
          steam = {
            enable = true;
            protontricks.enable = true;
            remotePlay.openFirewall = true;
            dedicatedServer.openFirewall = true;
            localNetworkGameTransfers.openFirewall = true;
            gamescopeSession.enable = true;
            extraCompatPackages = with pkgs; [
              proton-ge-bin
            ];
          };
          appimage = {
            enable = true;
            binfmt = true;
          };
          gamemode.enable = true;
        };

        environment.systemPackages = with pkgs; [ heroic ];
        services.lact.enable = true;

        hardware.graphics = {
          enable = true;
          enable32Bit = true;
        };

        my.allowedUnfreePackages = [
          "steam"
          "steam-original"
          "steam-unwrapped"
          "steam-run"
        ];

        systemd.tmpfiles.rules = [
          "d /persist/home/${username}/.local/share/Heroic 0700 ${username} users -"
          "d /persist/home/${username}/.local/share/Heroic/Prefixes 0700 ${username} users -"
          "d /persist/home/${username}/.local/share/Heroic/Prefixes/default 0700 ${username} users -"
        ];
      };

    home = {
      my.persistence.directories = [
        ".local/share/Steam"
        ".local/share/Heroic"
        ".config/heroic"
        ".local/state/Heroic"
      ];
    };
  };
}
