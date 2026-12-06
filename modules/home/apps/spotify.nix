{
  local.modules.spotify = {
    system = { pkgs, ... }: {
      my.allowedUnfreePackages = [ "spotify" ];
      environment.systemPackages = [ pkgs.spotify ];
    };
    home = {
      my.defaults.fullWidthApps = [ "spotify" ];
      my.persistence.directories = [
        ".config/spotify"
        ".cache/spotify"
      ];
    };
  };
}
