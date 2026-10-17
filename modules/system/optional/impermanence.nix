{ inputs, ... }:
{
  flake.modules.impermanence = {
    system =
      { config, ... }:
      let
        username = config.my.username;
      in
      {
        imports = [ inputs.impermanence.nixosModules.impermanence ];
        fileSystems."/persist".neededForBoot = true;
        programs.fuse.userAllowOther = true;
        age.identityPaths = [ "/persist/etc/age/key.txt" ];
        systemd.tmpfiles.rules = [
          "f /persist/etc/ssh/ssh_host_ed25519_key     0600 root root -"
          "f /persist/etc/ssh/ssh_host_ed25519_key.pub 0644 root root -"
          "f /persist/etc/ssh/ssh_host_rsa_key         0600 root root -"
          "f /persist/etc/ssh/ssh_host_rsa_key.pub     0644 root root -"
          "d /persist/home/${username}                  0700 ${username} users -"
          "d /persist/home/${username}/.ssh             0700 ${username} users -"
        ];
        environment.persistence."/persist" = {
          hideMounts = true;
          directories = [
            "/var/db/sudo"
            "/var/lib/nixos"
            "/var/lib/systemd"
            "/var/log"
          ]
          ++ config.my.persistence.directories;
          files = [
            "/etc/machine-id"
            "/etc/ssh/ssh_host_ed25519_key"
            "/etc/ssh/ssh_host_ed25519_key.pub"
            "/etc/ssh/ssh_host_rsa_key"
            "/etc/ssh/ssh_host_rsa_key.pub"
          ]
          ++ config.my.persistence.files;
          users.${username} = {
            directories = [
              "dotfiles"
              "Downloads"
              "Documents"
              "Pictures"
              "Projects"
              {
                directory = ".ssh";
                mode = "0700";
              }
              ".local/state/wireplumber"
            ];
          };
        };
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

    home =
      { config, ... }:
      {
        home.persistence."/persist" = {
          directories = config.my.persistence.directories;
          files = config.my.persistence.files;
        };
      };
  };
}
