_: {
  local.hardware.turnix = {
    boot.initrd.luks.devices.cryptdata = {
      device = "/dev/disk/by-partlabel/turnix-data";
      crypttabExtraOpts = [ "tpm2-device=auto" ];
    };

    fileSystems."/data" = {
      device = "/dev/mapper/cryptdata";
      fsType = "btrfs";
      options = [
        "noatime"
        "nofail"
        "compress=zstd"
      ];
    };
  };
}
