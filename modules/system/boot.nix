{ ... }:
{
  flake.modules.nixos.boot =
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
          description = "OS choice timeout timer";
        };
        silent = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Suppress kernel and boot messages";
        };
        plymouth.enable = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Enable Plymouth splash screen";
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
          description = "Plymouth theme to use";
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
