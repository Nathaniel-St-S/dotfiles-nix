_: {
  flake.modules.kde-connect = {
    system = { pkgs, ... }: {
      programs.kdeconnect = {
        enable = true;
        package = pkgs.valent;
      };
    };

    home = {
      my.persistence.directories = [
        ".config/valent"
        ".local/share/valent"
        ".cache/valent"
        ".config/dconf"
      ];
    };
  };
}
