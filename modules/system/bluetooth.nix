{ ... }:
{
  flake.nixosModules.bluetooth = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    services.blueman.enable = true;

    persist.system.directories = [
      "/var/lib/bluetooth"
    ];
  };
}
