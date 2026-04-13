{ ... }:
{
  flake.nixosModules.extraHardware = {
    hardware.enableRedistributableFirmware = true;
  };
}
