_: {
  local.hardware.turnix = {
    fileSystems."/data" = {
      device = "/dev/disk/by-partlabel/turnix-data";
      fsType = "btrfs";
      options = [
        "noatime"
        "nofail"
        "compress=zstd"
      ];
    };
  };
}
