{ inputs, ... }:
{
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"

  ];
  flake.modules.globals = {
    /*
      The are system level global options, so they can be pulled up into any module.
      That includes homeManager.
    */
    system = { lib, config, ... }: {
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
        /*
          impermanence keeps breaking builds on machines that don't have the module.
          Very annoying and I wish it would just build without it, but i understand why.
        */
        persistence = {
          directories = lib.mkOption {
            type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
            default = [ ];
          };
          files = lib.mkOption {
            type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
            default = [ ];
          };
        };
      };
      config = {
        home-manager.extraSpecialArgs = {
          username = config.my.username;
          flakePath = config.my.flakePath;
        };
      };
    };

    home = { lib, ... }: {
      # scripts and executables to be subscribed to pywal based theming
      options.colors.onReload = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };

      # impermanence home-manager modules options to stop breakage
      options.my.persistence = {
        directories = lib.mkOption {
          type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
          default = [ ];
        };
        files = lib.mkOption {
          type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
          default = [ ];
        };
      };
    };
  };
}
