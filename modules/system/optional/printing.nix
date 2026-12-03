_: {
  flake.modules.printing = {
    system =
      { pkgs, ... }:
      {
        services = {
          printing = {
            enable = true;
            browsed.enable = false;
            drivers = [ pkgs.epson-escpr2 ];
          };
          avahi = {
            enable = true;
            nssmdns4 = true;
            openFirewall = true;
          };
        };
        environment.etc."avahi/services/.keep".text = "";
        environment.systemPackages = with pkgs; [ system-config-printer ];

        hardware.printers = {
          ensurePrinters = [
            {
              name = "Epson_EcoTank_3850";
              location = "Home";
              description = "Epson ET-3850";
              deviceUri = "ipp://192.168.1.243:631/ipp/print";
              model = "epson-inkjet-printer-escpr2/Epson-ET-3850_Series-epson-escpr2-en.ppd";
            }
          ];
          ensureDefaultPrinter = "Epson_EcoTank_3850";
        };
      };
    home = {
      xdg.configFile."autostart/print-applet.desktop".text = ''
        [Desktop Entry]
        Hidden=true
      '';
    };
  };
}
