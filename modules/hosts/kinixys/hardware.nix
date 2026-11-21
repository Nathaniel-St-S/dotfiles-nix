_: {
  flake.hardware.kinixys = { lib, ... }: {
    hardware.facter.reportPath = ./facter.json;
    boot.kernelParams = [
      "i915.force_probe=!a7a1"
      "xe.force_probe=a7a1"
    ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.enableRedistributableFirmware = true;
  };
}
