_: {
  local.modules.cosmic = {
    system = {
      services.desktopManager.cosmic.enable = true;
      services.system76-scheduler.enable = true;
      environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = "1";
    };

    home = {
      my.persistence.directories = [
        ".config/cosmic"
        ".local/state/cosmic"
      ];
    };
  };
}
