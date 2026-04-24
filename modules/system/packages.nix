{ ... }:
{
  flake.nixosModules.packages =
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
        # NUR and Lix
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

        # Packages
        nixpkgs.config.allowUnfreePredicate =
          pkg: config.my.allowUnfree || builtins.elem (lib.getName pkg) config.my.allowedUnfreePackages;
        environment.systemPackages = with pkgs; [
          #Core Utils
          pciutils
          inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default

          # Nice to haves
          sioyek
          loupe

          # Compression tools
          zip
          unzip

          # Programming languages
          zig
          typst
          racket
          python315

          # Formatters
          nixfmt
          nixfmt-tree

          # (pkgs.mathematica.overrideAttrs (old: {
          #   src = /home/nathaniels/Downloads/Wolfram_14.3.0_LIN.sh;
          # }))
        ];

        # my.allowedUnfreePackages = [ "mathematica" ];

      };
    };
}
