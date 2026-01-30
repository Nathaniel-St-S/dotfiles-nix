{ inputs, config, ... }:
let
  username = config.my.username;
  cfg = config.flake.modules;
  hardware = config.flake.hardware;
  np = config.flake.profiles.nixos;
  hp = config.flake.profiles.homeManager;
in
{
  flake.nixosConfigurations.kinixys = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs username; };
    modules = [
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
            mount -t btrfs -o subvol=/ /dev/disk/by-uuid/f8fc5ea4-f5ca-45f5-a234-2d65ccf3deef /btrfs_tmp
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
      {
        my.boot = {
          timeout = 0;
          silent = true;
          plymouth = {
            enable = true;
            theme = "lone";
          };
        };
      }
      { networking.hostName = "kinixys"; }
      hardware.kinixys

      inputs.impermanence.nixosModules.impermanence
      inputs.agenix.nixosModules.default
      inputs.home-manager.nixosModules.home-manager

      np.laptop

      cfg.nixos.zsh
      cfg.nixos.vpn
      cfg.nixos.niri
      cfg.nixos.keyd
      cfg.nixos.weather
      cfg.nixos.impermanence
      cfg.nixos.addbooks
      cfg.nixos.spicetify

      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          extraSpecialArgs = {
            inherit inputs;
            username = username;
          };
          sharedModules = [
            inputs.nix-index-database.homeModules.nix-index
          ];
          users.${username} = {
            imports = [
              inputs.spicetify-nix.homeManagerModules.spicetify
              inputs.nixvim.homeModules.nixvim
              hp.graphical
              hp.bin
              cfg.homeManager.spicetify
              cfg.homeManager.zsh
              cfg.homeManager.eww
              cfg.homeManager.niri
            ];
          };
        };
      }

      # environment.systemPackages = [
      #   (pkgs.mathematica.overrideAttrs (old: {
      #     src = /home/nathaniels/Downloads/Wolfram_14.3.0_LIN.sh;
      #   }))
      # ];
    ];
  };
}
