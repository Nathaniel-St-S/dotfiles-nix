_: {
  local.modules.vesktop.home = {
    programs.vesktop.enable = true;
    my.defaults.fullWidthApps = [ "vesktop" ];
    my.persistence.directories = [ ".config/vesktop" ];
  };
}
