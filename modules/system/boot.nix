{ ... }:
{
  flake.nixosModules.boot =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      cfg = config.my.boot;
    in
    {
      options.my.boot = {
        bootloader = lib.mkOption {
          type = lib.types.enum [
            "systemd-boot"
            "grub"
          ];
          default = "systemd-boot";
        };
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
        kernel = lib.mkOption {
          type = lib.types.enum [
            "default"
            "zen"
            "xanmod"
            "cachyos"
          ];
          default = "default";
        };
      };

      config.boot = {
        blacklistedKernelModules = [ "algif_aead" ];
        loader = {
          systemd-boot = lib.mkIf (cfg.bootloader == "systemd-boot") {
            enable = true;
            configurationLimit = 5;
          };
          grub = lib.mkIf (cfg.bootloader == "grub") {
            enable = true;
            efiSupport = true;
            configurationLimit = 5;
            device = "nodev";
          };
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

        kernelPackages =
          {
            default = pkgs.linuxPackages_latest;
            zen = pkgs.linuxPackages_zen;
            xanmod = pkgs.linuxPackages_xanmod_latest;
            cachyos = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
          }
          .${cfg.kernel};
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
