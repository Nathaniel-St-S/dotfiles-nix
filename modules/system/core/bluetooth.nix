_: {
  flake.modules.bluetooth.system = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    services.blueman.enable = true;

    my.persistence.directories = [
      "/var/lib/bluetooth"
    ];
  };
}
