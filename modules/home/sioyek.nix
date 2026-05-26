_: {
  flake.homeManagerModules.sioyek = {

    home.persistence."/persist".directories = [ ".local/share/sioyek" ];

    programs.sioyek = {
      enable = true;
    };
  };
}
