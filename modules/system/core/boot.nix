_: {
  local.modules.boot.system =
    {
      lib,
      inputs,
      pkgs,
      config,
      ...
    }:
    let
      cfg = config.my.boot;
      recoveryPassFile = "${inputs.secrets}/hosts/${config.networking.hostName}/recovery-pass.txt";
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
            "nix-snowflake"
            "hands-of-nix"
          ];
          default = "nix-snowflake";
        };
        kernel = lib.mkOption {
          type = lib.types.enum [
            "default"
            "latest"
            "zen"
            "xanmod"
            "xanmod_latest"
            "xanmod_stable"
            "cachyos"
            "hardened"
          ];
          default = "default";
        };
        limitBoots = lib.mkOption {
          type = lib.types.bool;
          default = true;
        };
        bootLimit = lib.mkOption {
          type = lib.types.int;
          default = 5;
        };
      };

      config = {
        assertions = [
          {
            assertion = cfg.kernel != "cachyos" || (pkgs ? linuxPackages_cachyos);
            message = ''
              my.boot.kernel = "cachyos" requires adding "cachyos" to local.hosts.<name>.modules.
            '';
          }
        ];

        boot = {
          initrd.systemd.emergencyAccess =
            if builtins.pathExists recoveryPassFile then
              lib.strings.trim (builtins.readFile recoveryPassFile)
            else
              false;
          blacklistedKernelModules = [ "algif_aead" ];
          loader = {
            systemd-boot = lib.mkIf (cfg.bootloader == "systemd-boot") {
              enable = lib.mkDefault true;
              configurationLimit = lib.mkIf cfg.limitBoots cfg.bootLimit;
              editor = false;
            };
            grub = lib.mkIf (cfg.bootloader == "grub") {
              enable = lib.mkDefault true;
              efiSupport = true;
              configurationLimit = lib.mkIf cfg.limitBoots cfg.bootLimit;
              device = "nodev";
            };
            efi.canTouchEfiVariables = true;
            inherit (cfg) timeout;
          };

          plymouth = lib.mkIf cfg.plymouth.enable {
            enable = true;
            theme = cfg.plymouth.theme;
            themePackages =
              let
                custom = inputs.plymouth-themes.packages.${pkgs.stdenv.hostPlatform.system};
              in
              if custom ? ${cfg.plymouth.theme} then
                [ custom.${cfg.plymouth.theme} ]
              else
                [
                  (pkgs.adi1090x-plymouth-themes.override {
                    selected_themes = [ cfg.plymouth.theme ];
                  })
                ];
          };

          kernelPackages =
            {
              default = pkgs.linuxPackages;
              latest = pkgs.linuxPackages_latest;
              zen = pkgs.linuxPackages_zen;
              xanmod = pkgs.linuxPackages_xanmod;
              xanmod_latest = pkgs.linuxPackages_xanmod_latest;
              xanmod_stable = pkgs.linuxPackages_xanmod_stable;
              cachyos = pkgs.linuxPackages_cachyos or pkgs.linuxPackages;
              hardened = pkgs.linuxPackages_hardened;
            }
            .${cfg.kernel};

          consoleLogLevel = lib.mkIf cfg.silent 3;
          kernelParams = lib.mkIf cfg.silent [
            "quiet"
            "udev.log_level=3"
            "systemd.show_status=auto"
          ];
        };
      };
    };
}
