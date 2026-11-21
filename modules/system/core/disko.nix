{ inputs, ... }:
{
  flake.modules.disko.system =
    { lib, config, ... }:
    let
      bootLabel = "${config.networking.hostName}-boot";
      rootLabel = "${config.networking.hostName}-root";
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      options.my.disk.device = lib.mkOption {
        type = lib.types.str;
        description = "Disk disko formats at install time. Use a /dev/disk/by-id path.";
      };

      config.disko.devices.disk.main = {
        type = "disk";
        device = config.my.disk.device;
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              label = bootLabel;
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "fmask=0022"
                  "dmask=0022"
                ];
              };
            };
            root = {
              label = rootLabel;
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
                  "/@" = {
                    mountpoint = "/";
                  };
                  "/@nix" = {
                    mountpoint = "/nix";
                    mountOptions = [ "noatime" ];
                  };
                  "/@persist" = {
                    mountpoint = "/persist";
                  };
                  "/@snapshots" = {
                    mountpoint = "/.snapshots";
                  };
                };
                postCreateHook = ''
                  MNT=$(mktemp -d)
                  mount /dev/disk/by-partlabel/${rootLabel} "$MNT" -o subvol=/
                  btrfs subvolume snapshot -r "$MNT/@" "$MNT/@blank"
                  umount "$MNT"
                '';
              };
            };
          };
        };
      };
    };
}
