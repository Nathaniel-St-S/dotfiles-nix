_: {
  flake.modules.bluetooth.system = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    # noctalia has a built in bluetooth manager
    # services.blueman.enable = true;

    my.persistence.directories = [
      "/var/lib/bluetooth"
    ];
  };
}
