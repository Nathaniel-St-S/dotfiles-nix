_: {
  flake.modules.networking.system = {
    networking = {
      networkmanager = {
        enable = true;
        wifi = {
          backend = "wpa_supplicant";
        };
      };
      firewall.enable = true;
    };
    services.tailscale.enable = true;

    my.persistence.directories = [
      "/var/lib/tailscale"
      "/etc/NetworkManager/system-connections"
    ];
  };
}
