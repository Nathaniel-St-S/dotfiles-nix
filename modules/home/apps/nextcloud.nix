_: {
  flake.modules.nextcloud.home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        nextcloud-client
      ];

      my.persistence = {
        directories = [
          "Nextcloud"
          ".cache/Nextcloud"
          ".config/Nextcloud"
          ".local/share/Nextcloud"

          # So that the nextcloud login is remembered
          ".local/share/keyrings"
        ];
        # So that the nextcloud bookmark isnt' forgotten
        files = [ ".config/gtk-3.0/bookmarks" ];
      };
    };
}
