_: {
  flake.modules.packages.system =
    {
      lib,
      inputs,
      pkgs,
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
        nixpkgs.overlays = [
          (final: prev: {
            inherit (prev.lixPackageSets.latest)
              nixpkgs-review
              nix-eval-jobs
              nix-fast-build
              colmena
              ;
          })
          inputs.nix-cachyos-kernel.overlays.pinned
        ];
        nix.package = pkgs.lixPackageSets.latest.lix;

        nixpkgs.config.allowUnfreePredicate =
          pkg: config.my.allowUnfree || builtins.elem (lib.getName pkg) config.my.allowedUnfreePackages;
        environment.systemPackages = with pkgs; [
          # Core
          pciutils
          inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default

          # Compression tools
          zip
          unzip

          # Programming languages
          zig
          python3
          typst

          # Office suite
          libreoffice
          kdePackages.okular

          # Desktop
          mission-center
        ];
      };
    };
}
