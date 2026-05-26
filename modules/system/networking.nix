_: {
  flake.nixosModules.networking = {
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

    environment.persistence."/persist".directories = [
      "/var/lib/tailscale"
      "/etc/NetworkManager/system-connections"
    ];
  };
}
