_: {
  flake.nixosModules.games =
    { pkgs, config, ... }:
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

      home-manager.users.${username} = {
        programs.rofi.plugins = with pkgs; [ rofi-games ];
        home.persistence."/persist".directories = [
          ".local/share/Steam"
          ".local/share/Heroic"
          ".config/heroic"
          ".local/state/Heroic"
        ];
      };
    };
}
