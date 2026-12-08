_: {
  local.modules.btrfs-backups.system =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.btrfsBackups;
      hasExtraDirs = cfg.extraBackupDirs != [ ];
    in
    {
      options.my.btrfsBackups.extraBackupDirs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [ "/data/backups/sinixt" ];
        description = "Additional Btrfs directories on separate drives to receive incremental @persist snapshots.";
      };

      config = {
        fileSystems."/btrfs" = {
          device = config.my.rootDevice;
          fsType = "btrfs";
          options = [
            "subvolid=5"
            "noatime"
          ];
        };

        systemd.services.init-btrfs-backup-dirs = lib.mkIf hasExtraDirs {
          description = "Create off-drive Btrfs backup target directories";
          wantedBy = [ "multi-user.target" ];
          unitConfig.RequiresMountsFor = cfg.extraBackupDirs;
          path = [ pkgs.util-linux ];
          serviceConfig.Type = "oneshot";
          script = lib.concatMapStringsSep "\n" (dir: ''
            p=${lib.escapeShellArg dir}
            while [ ! -e "$p" ]; do
              p=$(dirname "$p")
            done
            target=$(findmnt -n -o TARGET --target "$p")
            fstype=$(findmnt -n -o FSTYPE --target "$p")
            if [ "$target" != "/" ] && [ "$fstype" = "btrfs" ]; then
              mkdir -p ${lib.escapeShellArg dir}
            fi
          '') cfg.extraBackupDirs;
        };

        services.btrbk.instances.persist = {
          onCalendar = "hourly";
          settings = {
            timestamp_format = "long";
            snapshot_preserve_min = "2d";
            snapshot_preserve = "14d 4w 3m";
            target_preserve_min = "latest";
            target_preserve = "14d 4w 6m";

            volume."/btrfs" = {
              snapshot_dir = "@snapshots";
              subvolume."@persist" = lib.optionalAttrs hasExtraDirs {
                target = lib.genAttrs cfg.extraBackupDirs (_: { });
              };
            };
          };
        };

        systemd.services.btrbk-persist = lib.mkIf hasExtraDirs {
          after = [ "init-btrfs-backup-dirs.service" ];
        };

        services.btrfs.autoScrub = {
          enable = true;
          fileSystems = [ "/" ];
        };
      };
    };
}
