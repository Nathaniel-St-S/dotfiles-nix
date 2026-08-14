{
  flake.modules.libreoffice.home = { pkgs, ... }: {
    home.packages = with pkgs; [
      libreoffice
      # The only good pdf viewer on linux unfortunately
      kdePackages.okular
    ];

    my.persistence = {
      files = [ ".config/okularrc" ];
      directories = [
        ".config/libreoffice"
        # ".cache/libreoffice"
        ".local/share/okular"
      ];
    };
  };
}
