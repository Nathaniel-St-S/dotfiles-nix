{
  flake.modules.libreoffice.home = { pkgs, ... }: {
    home.packages = with pkgs; [
      libreoffice
      # Maybe I don't need a good viewer
      evince
    ];

    my.persistence = {
      directories = [
        ".config/libreoffice"
        # ".cache/libreoffice"
      ];
    };
  };
}
