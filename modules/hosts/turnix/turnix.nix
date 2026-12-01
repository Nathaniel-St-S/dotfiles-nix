{ inputs, self, ... }:
let
  p = self.profiles;
in
{
  flake.nixosConfigurations.turnix = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };
    modules = [
      p.turnix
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
                stateVersion = "26.05";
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
        networking.hostName = "turnix";
        system.stateVersion = "26.05";
      }
      { my.disk.device = "/dev/disk/by-id/nvme-Micron_3400_MTFDKBA512TFH_222839882938"; }
      {
        services.logind.settings.Login = {
          HandleLidSwitch = "suspend";
          HandleLidSwitchExternalPower = "suspend";
        };
      }
    ];
  };
}
