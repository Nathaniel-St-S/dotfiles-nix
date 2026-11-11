{ inputs, self, ... }:
let
  p = self.profiles;
in
{
  flake.nixosConfigurations.kinixys = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };
    modules = [
      p.kinixys
      (
        { config, ... }:
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = {
              inherit inputs;
            };
            sharedModules = [
              inputs.nix-index-database.homeModules.nix-index
            ];
            users.${config.my.username} = {
              home = {
                username = config.my.username;
                homeDirectory = "/home/${config.my.username}";
                stateVersion = "25.11";
              };
              programs.home-manager.enable = true;
              xdg.configFile."git/allowed_signers".text = ''
                ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINiXoh2BrTzjZZLCbyCMEOC0qBLs54hd6y4v4lIxfolU savoury.nathaniel@gmail.com
              '';
            };
          };
        }
      )
      {
        my.boot = {
          timeout = 0;
          silent = true;
          plymouth = {
            enable = true;
            theme = "hands-of-nix";
          };
          kernel = "latest";
        };
      }
      {
        networking.hostName = "kinixys";
        system.stateVersion = "25.11";
      }
      {
        services.logind.settings.Login = {
          HandleLidSwitch = "suspend";
          HandleLidSwitchExternalPower = "suspend";
        };
      }
    ];
  };
}
