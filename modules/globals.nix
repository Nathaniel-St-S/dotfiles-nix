{ inputs, lib, ... }:
let
  persistenceOpts = {
    directories = lib.mkOption {
      type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
      default = [ ];
    };
    files = lib.mkOption {
      type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
      default = [ ];
    };
  };
in
{
  systems = [ "x86_64-linux" ];

  local.modules.globals = {
    system =
      { config, pkgs, ... }:
      {
        imports = [
          inputs.home-manager.nixosModules.home-manager
          inputs.agenix.nixosModules.default
          inputs.lix-module.nixosModules.default
        ];

        options.my = {
          username = lib.mkOption {
            type = lib.types.str;
            default = "nathaniels";
          };
          flakePath = lib.mkOption {
            type = lib.types.str;
            default = "/home/${config.my.username}/Dotfiles";
          };
          rootDevice = lib.mkOption {
            type = lib.types.str;
            default = config.fileSystems."/".device;
          };
          persistence = persistenceOpts // {
            warnIfDisabled = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Warn when my.persistence.* has entries on a host without preservation enabled.";
            };
          };
          theme = {
            cursor = {
              name = lib.mkOption {
                type = lib.types.str;
                default = "Bibata-Modern-Ice";
              };
              size = lib.mkOption {
                type = lib.types.int;
                default = 24;
              };
              package = lib.mkOption {
                type = lib.types.package;
                default = pkgs.bibata-cursors;
              };
            };

            fonts = {
              mono = {
                name = lib.mkOption {
                  type = lib.types.str;
                  default = "Maple Mono NF";
                  description = "Font family used by terminals.";
                };
                fontconfig = lib.mkOption {
                  type = lib.types.str;
                  default = "Maple Mono NF CN";
                  description = "Fontconfig default monospace family.";
                };
                size = lib.mkOption {
                  type = lib.types.number;
                  default = 15;
                };
                package = lib.mkOption {
                  type = lib.types.package;
                  default = pkgs.maple-mono.NF-CN-unhinted;
                };
              };

              sans = {
                name = lib.mkOption {
                  type = lib.types.str;
                  default = "Rubik";
                };
                size = lib.mkOption {
                  type = lib.types.number;
                  default = 11;
                };
                package = lib.mkOption {
                  type = lib.types.package;
                  default = pkgs.rubik;
                };
              };
            };
          };
        };

        config = {
          environment.systemPackages = [
            inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
          home-manager.extraSpecialArgs = {
            username = config.my.username;
            flakePath = config.my.flakePath;
          };
        };
      };

    home =
      { osConfig, ... }:
      {
        options.my = {
          persistence = persistenceOpts;
          theme = lib.mkOption {
            type = lib.types.attrs;
            readOnly = true;
            default = osConfig.my.theme;
            description = "Read-only mirror of NixOS my.theme.";
          };
        };
      };
  };
}
