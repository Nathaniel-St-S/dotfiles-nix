_: {
  flake.modules.networking.system = {
    networking = {
      networkmanager = {
        enable = true;
        wifi = {
          macAddress = "random";
          scanRandMacAddress = true;
          powersave = true;
        };
      };
      stevenblack.enable = true;
      firewall.enable = true;
    };
    services.resolved.dnsovertls = "opportunistic";
    services.tailscale.enable = true;

    my.persistence.directories = [
      "/var/lib/tailscale"
      "/var/lib/NetworkManager"
      "/etc/NetworkManager/system-connections"
    ];
  };
}
