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
        flakePath = lib.mkOption {
          type = lib.types.str;
          default = "/home/${config.my.username}/dotfiles";
        };
      };
    };
}
