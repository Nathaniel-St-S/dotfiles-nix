_: {
  local.modules.budgie = {
    system = {
      services.desktopManager.budgie.enable = true;
    };

    home = {
      my.persistence.directories = [
        ".config/budgie-desktop"
        ".config/budgie-extras"
        ".config/dconf"
        ".local/share/budgie-desktop"
      ];
    };
  };
}
