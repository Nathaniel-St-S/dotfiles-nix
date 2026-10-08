_: {
  flake.modules.steam = {
    system = { pkgs, ... }: {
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
        # appimage = {
        #   enable = true;
        #   binfmt = true;
        # };
        gamemode.enable = true;
      };

      # services.lact.enable = true;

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
    };

    home = {
      my.persistence.directories = [
        ".local/share/Steam"
        ".local/share/icons"
        ".local/share/applications"
      ];
    };
  };
}
