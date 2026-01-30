{ ... }:
{
  config.flake.modules.nixos.extra-hardware = {
    hardware.enableRedistributableFirmware = true;
  };
}
