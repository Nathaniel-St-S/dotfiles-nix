_: {
  flake.modules.vesktop.home = {
    programs.vesktop.enable = true;
    my.persistence.directories = [ ".config/vesktop" ];
  };
}
