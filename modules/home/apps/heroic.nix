_: {
  flake.modules.heroic = {
    system =
      { config, pkgs, ... }:
      let
        username = config.my.username;
      in
      {
        programs = {
          # appimage = {
          #   enable = true;
          #   binfmt = true;
          # };
          gamemode.enable = true;
        };

        environment.systemPackages = with pkgs; [ heroic ];
        # services.lact.enable = true;

        hardware.graphics = {
          enable = true;
          enable32Bit = true;
        };

        systemd.tmpfiles.rules = [
          "d /persist/home/${username}/.local/share/Heroic 0700 ${username} users -"
          "d /persist/home/${username}/.local/share/Heroic/Prefixes 0700 ${username} users -"
          "d /persist/home/${username}/.local/share/Heroic/Prefixes/default 0700 ${username} users -"
        ];
      };

    home = {
      my.persistence.directories = [
        ".local/share/Heroic"
        ".config/heroic"
        ".local/state/Heroic"
      ];
    };
  };
}
