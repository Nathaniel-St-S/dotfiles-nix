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
          # The above path is also needed for VSCode.
          # If Nextcloud is ever removed, make sure to update vscode.
        ];
        # So that the nextcloud bookmark isnt' forgotten
        files = [ ".config/gtk-3.0/bookmarks" ];
      };
    };
}
