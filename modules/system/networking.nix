{ ... }:
{
  flake.nixosModules.networking = {
    networking = {
      networkmanager = {
        enable = true;
        wifi = {
          backend = "wpa_supplicant";
        };
      };
      firewall = {
        enable = true;
        # allowedTCPPorts = [ 57621 ];
        # allowedUDPPorts = [ 5353 ];
      };
    };
    services.tailscale.enable = true;

    persist.system.directories = [
      "/var/lib/tailscale"
      "/etc/NetworkManager/system-connections"
    ];
  };
}
