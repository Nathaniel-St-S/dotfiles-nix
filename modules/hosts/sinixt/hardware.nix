_: {
  local.hardware.sinixt = {
    boot.kernelParams = [ "amdgpu.ppfeaturemask=0xfffd7fff" ];

    fileSystems."/data" = {
      device = "/dev/disk/by-uuid/9b794f49-2ee9-4d6b-9176-a13eab0d3f81";
      fsType = "btrfs";
      options = [
        "defaults"
        "noatime"
        "compress=zstd"
        "nofail"
      ];
    };

    hardware.amdgpu.opencl.enable = true;
  };
}
