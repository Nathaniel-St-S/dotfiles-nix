{ inputs, ... }:
{
  flake.modules.preservation = {
    system =
      { lib, config, ... }:
      let
        username = config.my.username;
        hm = config.home-manager.users.${username}.my.persistence;
      in
      {
        imports = [ inputs.preservation.nixosModules.preservation ];
        fileSystems."/persist".neededForBoot = true;
        age.identityPaths = [ "/persist/etc/age/key.txt" ];
        systemd.tmpfiles.rules = [
          "d /persist/home/${username}                  0700 ${username} users -"
          "d /persist/home/${username}/.ssh             0700 ${username} users -"
        ];
        preservation = {
          enable = true;
          preserveAt."/persist" = {
            commonMountOptions = [ "x-gvfs-hide" ];
            directories = [
              {
                directory = "/var/lib/nixos";
                inInitrd = true;
              }
              "/var/lib/systemd"
              "/var/log"
            ]
            ++ lib.unique (config.my.persistence.directories);
            files = [
              {
                file = "/etc/machine-id";
                inInitrd = true;
              }
            ]
            ++ lib.unique (config.my.persistence.files);
            users.${username} = {
              commonMountOptions = [ "x-gvfs-hide" ];
              directories = [
                "Documents"
                "Dotfiles"
                "Pictures"
                "Projects"
                {
                  directory = ".ssh";
                  mode = "0700";
                }
                ".local/state/wireplumber"
              ]
              ++ lib.unique (hm.directories);
              files = lib.unique (hm.files);
            };
          };
        };
        boot.initrd.systemd.services.rollback = {
          description = "Rollback btrfs root to blank snapshot";
          wantedBy = [ "initrd.target" ];
          after = [ "initrd-root-device.target" ];
          before = [ "sysroot.mount" ];
          unitConfig.DefaultDependencies = "no";
          serviceConfig.Type = "oneshot";
          script = ''
            mkdir -p /btrfs_tmp
            mount -t btrfs -o subvol=/ ${config.my.rootDevice} /btrfs_tmp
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
      };
  };
}
