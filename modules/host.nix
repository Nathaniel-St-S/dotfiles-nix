{
  config,
  lib,
  self,
  dlib,
  ...
}:
let
  top = config;
  inherit (lib) mkOption types;

  registry = { inherit (top.local) modules profiles hardware; };
  version = types.strMatching "[0-9]{2}\\.[0-9]{2}";
in
{
  options.local.hosts = mkOption {
    default = { };
    description = ''
      use dlib.mkHost to fill out the nixosConfiguration boilerplate
    '';

    type = types.attrsOf (
      types.submodule (
        { config, ... }:
        {
          options = {
            system = mkOption {
              type = types.enum [
                "x86_64-linux"
                "aarch64-linux"
              ];
              default = "x86_64-linux";
            };

            stateVersion = mkOption {
              type = version;
              example = "25.11";
            };

            homeStateVersion = mkOption {
              type = version;
              default = config.stateVersion;
              defaultText = "same as stateVersion";
            };

            disk = mkOption {
              type = types.nullOr (types.strMatching "/dev/disk/by-id/.+");
              default = null;
              description = "Disk disko formats at install time. Must be a by-id disk path.";
            };

            kernel = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Linux kernel to boot for this host.";
            };

            facterReport = mkOption {
              type = types.nullOr types.path;
              default = null;
              example = lib.literalExpression "./facter.json";
            };

            profiles = mkOption {
              type = types.listOf (types.enum (lib.attrNames top.local.profiles));
              default = [ ];
              description = "Profiles on top of nixosCore + homeManagerCore.";
            };

            modules = mkOption {
              type = types.listOf (types.enum (lib.attrNames top.local.modules));
              default = [ ];
              description = "Individual local.modules.<name> to enable on this host.";
            };

            extraModules = mkOption {
              type = types.listOf types.deferredModule;
              default = [ ];
              description = "Host-only NixOS config that doesn't deserve a module of its own.";
            };

            homeModules = mkOption {
              type = types.listOf types.deferredModule;
              default = [ ];
              description = "Host-only home-manager config.";
            };
          };
        }
      )
    );
  };

  config.flake.nixosConfigurations =
    top.local.hosts
    |> lib.mapAttrs (
      name: host:
      dlib.mkHost {
        inherit
          self
          registry
          name
          host
          ;
      }
    );
}
