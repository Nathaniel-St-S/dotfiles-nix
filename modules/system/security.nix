{ ... }:
{
  flake.nixosModules.security = {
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
