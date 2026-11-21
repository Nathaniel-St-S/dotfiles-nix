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
      { my.disk.device = "/dev/disk/by-id/nvme-CT500P2SSD8_2222E6376D22"; }
      {
        services.logind.settings.Login = {
          HandleLidSwitch = "suspend";
          HandleLidSwitchExternalPower = "suspend";
        };
      }
    ];
  };
}
