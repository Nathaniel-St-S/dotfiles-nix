_: {
  flake.nixosModules.portal =
    { pkgs, ... }:
    {
      xdg.portal = {
        enable = true;
        extraPortals = [
          pkgs.xdg-desktop-portal-gtk
          pkgs.xdg-desktop-portal-wlr
        ];
        config.common = {
          default = "wlr";
          "org.freedesktop.impl.portal.Settings" = "gtk";
        };
      };
      services.printing.enable = true;
    };
}
