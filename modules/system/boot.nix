{ ... }:
{
  flake.nixosModules.boot =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.my.boot;
    in
    {
      options.my.boot = {
        timeout = lib.mkOption {
          type = lib.types.int;
          default = 10;
        };
        silent = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        plymouth.enable = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        plymouth.theme = lib.mkOption {
          type = lib.types.enum [
            "angular_alt"
            "colorful"
            "cuts"
            "lone"
            "loader_2"
            "loader_alt"
            "rings"
          ];
          default = "lone";
        };
      };

      config.boot = {
        loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
          timeout = cfg.timeout;
        };

        plymouth = lib.mkIf cfg.plymouth.enable {
          enable = true;
          theme = cfg.plymouth.theme;
          themePackages = [
            (pkgs.adi1090x-plymouth-themes.override {
              selected_themes = [ cfg.plymouth.theme ];
            })
          ];
        };

        kernelPackages = pkgs.linuxPackages_latest;
      }
      // lib.optionalAttrs cfg.silent {
        consoleLogLevel = 3;
        initrd.verbose = false;
        kernelParams = [
          "quiet"
          "udev.log_level=3"
          "systemd.show_status=auto"
        ];
      };
    };
}
