_: {
  flake.modules.power.system = {
    services = {
      thermald.enable = false;
      tlp.enable = false;
      upower.enable = true;
      power-profiles-daemon.enable = true;
      # tuned = true;
    };
  };
}
