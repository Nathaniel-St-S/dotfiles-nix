_: {
  flake.modules.power.system = {
    powerManagement.enable = false;
    services = {
      thermald.enable = false;
      tlp.enable = false;
      upower.enable = true;
      power-profiles-daemon.enable = true;
      # tuned = true;
    };
  };
}
