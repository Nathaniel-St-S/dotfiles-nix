{ ... }:
{
  flake.modules.nixos.networking = {
    networking = {
      networkmanager.enable = true;
      firewall = {
        enable = true;
        # allowedTCPPorts = [ 57621 ];
        # allowedUDPPorts = [ 5353 ];
      };
    };
    services.tailscale.enable = true;
  };
}
