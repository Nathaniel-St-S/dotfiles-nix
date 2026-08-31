_: {
  flake.modules.display.system =
    { pkgs, ... }:
    let
      sddm-theme = pkgs.sddm-astronaut.override { embeddedTheme = "pixel_sakura"; };
    in
    {
      services.seatd.enable = true;
      security.pam.services.sddm.enableGnomeKeyring = true;

      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        theme = "sddm-astronaut-theme";
        package = pkgs.kdePackages.sddm;
        extraPackages = [
          sddm-theme
          pkgs.kdePackages.qtmultimedia
        ];
      };

      environment.systemPackages = with pkgs; [
        sddm-theme
        kdePackages.qtmultimedia
      ];
    };
}
