{ ... }:
{
  flake.nixosModules.steam =
    { pkgs, config, ... }:
    let
      username = config.my.username;
    in
    {
      programs.steam = {
        enable = true;
        # protontricks.enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        # gamescopeSession.enable = true;
        # extraCompatPackages = with pkgs; [
        #   proton-ge-bin
        # ];
      };

      # programs.gamemode.enable = true;

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      # programs.appimage.enable = true;
      # programs.appimage.binfmt = true;

      my.allowedUnfreePackages = [
        "steam"
        "steam-original"
        "steam-unwrapped"
        "steam-run"
      ];

      home-manager.users.${username} = {
        home.persistence."/persist".directories = [
          ".local/share/Steam"
          ".steam"
        ];
        # home.persistence."/persist".files = [ ".steampid" ];
      };
    };
}
