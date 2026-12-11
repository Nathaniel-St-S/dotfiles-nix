_: {
  local.modules.networking.system = {
    networking = {
      networkmanager = {
        enable = true;
        wifi = {
          backend = "iwd";
          powersave = true;
        };
        settings.keyfile.path = "/persist/etc/NetworkManager/system-connections";
      };
      wireless.iwd = {
        enable = true;
        settings = {
          General = {
            AddressRandomization = "network";
            AddressRandomizationRange = "full";
          };
        };
      };
      stevenblack.enable = true;
      firewall.enable = true;
    };
    services.resolved.settings.Resolve.DNSOverTLS = "opportunistic";
    services.tailscale.enable = true;
    systemd.services.NetworkManager-wait-online.enable = false;
    my.persistence.directories = [
      "/var/lib/tailscale"
      "/var/lib/NetworkManager"
      "/var/lib/iwd"
    ];
  };
}
