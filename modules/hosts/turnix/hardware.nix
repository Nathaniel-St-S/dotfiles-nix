_: {
  flake.hardware.turnix =
    { lib, ... }:
    {
      hardware.facter.reportPath = ./facter.json;
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.enableRedistributableFirmware = true;
    };
}
