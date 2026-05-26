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
        flakePath = lib.mkOption {
          type = lib.types.str;
          default = "/home/${config.my.username}/dotfiles";
        };
      };

      config = {
        home-manager.extraSpecialArgs = {
          username = config.my.username;
          flakePath = config.my.flakePath;
        };
      };
    };
}
