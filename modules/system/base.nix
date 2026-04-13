{ inputs, ... }:
{
  flake.nixosModules.base =
    { lib, config, ... }:
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager
        inputs.agenix.nixosModules.default
      ];

      options.my = {
        username = lib.mkOption {
          type = lib.types.str;
          default = "nathaniels";
        };
        homeDirectory = lib.mkOption {
          type = lib.types.str;
          default = "/home/${config.my.username}";
        };
        stateVersion = lib.mkOption {
          type = lib.types.str;
          default = "25.11";
        };
      };

      options.persist = {
        system.directories = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
        system.files = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
        home.directories = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
        home.files = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
      };

      options.colors.onReload = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };
    };
}
