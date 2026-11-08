_: {
  flake.modules.btrfs-backups.system = { config, ... }: {
    fileSystems."/btrfs" = {
      device = config.my.rootDevice;
      fsType = "btrfs";
      options = [
        "subvolid=5"
        "noatime"
      ];
    };

    services.btrbk.instances.persist = {
      onCalendar = "hourly";
      settings = {
        snapshot_preserve_min = "2d";
        snapshot_preserve = "14d 4w 3m";
        volume."/btrfs" = {
          snapshot_dir = "@snapshots";
          subvolume."@persist" = { };
        };
      };
    };

    services.btrfs.autoScrub = {
      enable = true;
      fileSystems = [ "/" ];
    };
  };
}
