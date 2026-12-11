{ inputs, ... }:
{
  local.modules.disko.system =
    { lib, config, ... }:
    let
      bootLabel = "${config.networking.hostName}-boot";
      rootLabel = "${config.networking.hostName}-root";
      rootFs =
        if config.my.disk.encrypt then "/dev/mapper/cryptroot" else "/dev/disk/by-partlabel/${rootLabel}";
      btrfs = {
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
          mount ${rootFs} "$MNT" -o subvol=/
          btrfs subvolume snapshot -r "$MNT/@" "$MNT/@blank"
          umount "$MNT"
        '';
      };
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      options.my.disk = {
        device = lib.mkOption {
          type = lib.types.str;
          description = "Disk disko formats at install time. Use a /dev/disk/by-id path.";
        };
        encrypt = lib.mkEnableOption "LUKS on the root partition";
      };

      config.disko.devices.disk.main =
        {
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
                    "fmask=0077"
                    "dmask=0077"
                  ];
                };
              };
              root = {
                label = rootLabel;
                size = "100%";
                content =
                  if config.my.disk.encrypt then
                    {
                      type = "luks";
                      name = "cryptroot";
                      settings.crypttabExtraOpts = [ "tpm2-device=auto" ];
                      content = btrfs;
                    }
                  else
                    btrfs;
              };
            };
          };
        };
    };
}
