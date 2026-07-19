_: {
  flake.modules.security.system = {
    security = {
      polkit = {
        enable = true;
      };
      sudo = {
        enable = true;
        wheelNeedsPassword = true;
        extraConfig = ''
          Defaults insults
        '';
      };
      protectKernelImage = true;
    };

  };
}
