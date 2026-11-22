_: {
  flake.hardware.kinixys = { lib, ... }: {
    boot.kernelParams = [
      "i915.force_probe=!a7a1"
      "xe.force_probe=a7a1"
    ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware = {
      facter = {
        reportPath = ./facter.json;
        detected.dhcp.enable = false;
      };
      enableRedistributableFirmware = true;
    };
  };
}
