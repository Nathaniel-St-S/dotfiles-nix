_: {
  local.modules.security.system = { lib, config, ... }: {
    security = {
      polkit = {
        enable = true;
        enablePkexecWrapper = true;
      };
      sudo = {
        enable = true;
        wheelNeedsPassword = true;
        extraConfig = ''
          Defaults lecture=never
          Defaults insults
        '';
      };
      protectKernelImage = true;
    };
    services.gnome.gnome-keyring.enable = lib.mkIf (config.my.session.displayManager != "none") true;
  };
}
