{ inputs, self, ... }:
let
  n = self.nixosModules;
  p = self.profiles;
  h = self.homeManagerModules;
in
{
  flake.nixosConfigurations.sinixt = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };
    modules = [
      self.hardware.sinixt
      p.base
      p.bin
      p.graphical
      p.hmBase
      n.games
      n.vpn
      n.keyd
      n.impermanence
      n.zram
      n.power
      n.editing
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
              inputs.spicetify-nix.homeManagerModules.spicetify
              inputs.eww-config.homeManagerModules.default
              h.vesktop
            ];
            users.${config.my.username} = {
              home = {
                username = config.my.username;
                homeDirectory = "/home/${config.my.username}";
                stateVersion = "25.11";
              };
              programs.home-manager.enable = true;
              xdg.configFile."git/allowed_signers".text = ''
                ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP8Jt519Su1Eu/JNwrdt2rFz/eyQpwNAdhvMJW8V6V2l savoury.nathaniel@gmail.com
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
          kernel = "xanmod";
        };
      }
      {
        networking.hostName = "sinixt";
        system.stateVersion = "25.11";
      }
      (
        { config, ... }:
        {
          age.secrets.weather = {
            file = "${inputs.secrets}/misc/weather.age";
            owner = config.my.username;
          };
        }
      )
      (
        { config, ... }:
        let
          username = config.my.username;
        in
        {
          systemd.services.init-data-dir = {
            description = "Create /data user directory";
            wantedBy = [ "multi-user.target" ];
            after = [ "data.mount" ];
            requires = [ "data.mount" ];
            serviceConfig.Type = "oneshot";
            script = ''
              mkdir -p /data/${username}
              chown ${username}:users /data/${username}
              chmod 0700 /data/${username}
              ln -sfn /data/${username}/ /home/${username}/data
            '';
          };
        }
      )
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
            mount -t btrfs -o subvol=/ /dev/disk/by-uuid/1988a842-3cfa-429c-a912-27b4a246d3fb /btrfs_tmp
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
