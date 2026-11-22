_: {
  flake.hardware.turnix =
    { lib, ... }:
    {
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
