_: {
  local.modules.settings.system =
    {
      self,
      lib,
      config,
      ...
    }:
    {
      options.my = {
        allowUnfree = lib.mkEnableOption "globally allow all unfree packages";
        allowedUnfreePackages = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
        };
      };

      config = {
        nixpkgs.config.allowUnfreePredicate =
          pkg: config.my.allowUnfree || builtins.elem (lib.getName pkg) config.my.allowedUnfreePackages;

        programs.nano.enable = false;
        environment.defaultPackages = [ ];

        system = {
          configurationRevision =
            let
              date = builtins.substring 0 8 (self.lastModifiedDate or "00000000");
              rev = self.shortRev or self.dirtyShortRev or "unknown";
            in
            "${date}-${rev}";
          nixos = {
            label =
              let
                hash = builtins.substring 0 7 (self.shortRev or self.dirtyRev or "unknown");
                state = if self ? rev then "clean" else "dirty";
                date = builtins.substring 0 8 (self.lastModifiedDate or "00000000");
              in
              "${hash}-${state}-${date}";
            extraOSReleaseArgs = {
              PRETTY_NAME = "NixOS {${config.networking.hostName}} (${config.system.configurationRevision})";
              ANSI_COLOR = "38;2;126;186;228";
              HOME_URL = "https://codeberg.org/Nathaniel-St-S/dotfiles-nix";
              LOGO = "nix-snowflake";
            };
          };
          etc = {
            overlay = {
              enable = true;
              mutable = false;
            };
          };
        };
        services.fwupd.enable = true;
        nix = {
          optimise.automatic = true; # replaces auto-optimise-store
          channel.enable = false;
          settings = {
            # omg this and the channel setting above get rid of ~/.nix-profile and ~/.nix-defexpr
            # the two most annoying files ever
            use-xdg-base-directories = true;
            allow-import-from-derivation = false;
            warn-dirty = false;
            flake-registry = "";
            min-free = 5 * 1024 * 1024 * 1024; # 5G
            max-free = 20 * 1024 * 1024 * 1024; # 20G
            max-jobs = lib.mkDefault "auto";
            http-connections = 50;
            max-substitution-jobs = 32;
            stalled-download-timeout = 30;
            log-lines = 50;
            connect-timeout = 5;
            auto-allocate-uids = true;
            use-cgroups = true;
            extra-substituters = [
              "https://afnix-hydra.s3-bulk-web.afnix.fr/" # lix cache
              "https://noctalia.cachix.org" # noctalia bindings for nixos
              "https://nix-community.cachix.org" # extra nix community cache
            ];
            extra-trusted-public-keys = [
              "afnix:oqt801y+IwJ09XRtNDQYCKb7zuCw9DQXQk8fDWPkwxM=" # lix pkgs key
              "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" # noctalia key
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" # community cache key
            ];
            experimental-features = [
              "nix-command"
              "flakes"
              "cgroups"
              "auto-allocate-uids"
              "pipe-operator"
            ];
            fallback = true; # build from source if a cache is down. *cough* *cough* xdd
          };
        };
        documentation.enable = false;
      };
    };
}
