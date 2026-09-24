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
              # inputs.nix-index-database.homeModules.nix-index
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
            theme = "lone";
          };
          kernel = "default";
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
      {

        boot.initrd.systemd.enable = true;
        boot.initrd.systemd.services.rollback = {
          description = "Rollback btrfs root to blank snapshot";
          wantedBy = [ "initrd.target" ];
          after = [ "initrd-root-device.target" ];
          before = [ "sysroot.mount" ];
          unitConfig.DefaultDependencies = "no";
          serviceConfig.Type = "oneshot";
          script = ''
            mkdir -p /btrfs_tmp
            mount -t btrfs -o subvol=/ /dev/disk/by-uuid/01609458-0afe-4c33-8b5e-cedaf29e0a8d /btrfs_tmp
            delete_subvolume_recursively() {
              IFS=$'\n'
              for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
                delete_subvolume_recursively "/btrfs_tmp/$i"
              done
              btrfs subvolume delete "$1"
            }
            delete_subvolume_recursively /btrfs_tmp/@
            btrfs subvolume snapshot /btrfs_tmp/@blank /btrfs_tmp/@
            umount /btrfs_tmp
          '';
        };
      }
    ];
  };
}
