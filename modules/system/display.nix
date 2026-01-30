{ ... }:
{
  flake.modules.nixos.display =
    { pkgs, ... }:
    {

      services.seatd.enable = true;

      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        theme = "sddm-astronaut-theme";
        package = pkgs.kdePackages.sddm;
        extraPackages =
          let
            theme = pkgs.sddm-astronaut.override { embeddedTheme = "pixel_sakura"; };
          in
          [
            theme
            pkgs.kdePackages.qtmultimedia
          ];
      };

      environment.systemPackages =
        with pkgs;
        let
          sddm-theme = pkgs.sddm-astronaut.override { embeddedTheme = "pixel_sakura"; };
        in
        [
          sddm-theme
          kdePackages.qtmultimedia
        ];
    };
}
