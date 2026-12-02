_: {
  flake.modules.mullvad.system =
    { pkgs, config, ... }:
    {
      services.mullvad-vpn = {
        enable = true;
        gui.enable = true;
      };
      services.resolved.enable = true;
      environment.etc."mullvad-vpn".source = "/persist/etc/mullvad-vpn";

      networking = {
        firewall = {
          allowedUDPPorts = [ 41641 ];
          checkReversePath = "loose";
        };
        nftables = {
          enable = true;
          checkRuleset = false;
          tables.mullvad-tailscale = {
            family = "inet";
            content = ''
              chain bypass-out {
                type route hook output priority -1; policy accept;
                ip daddr 100.64.0.0/10   ct mark set 0x00000f41 meta mark set 0x6d6f6c65
                ip daddr 100.100.100.100 ct mark set 0x00000f41 meta mark set 0x6d6f6c65
                ip6 daddr fd7a:115c::/32 ct mark set 0x00000f41 meta mark set 0x6d6f6c65
                ip daddr 192.168.122.0/24 ct mark set 0x00000f41 meta mark set 0x6d6f6c65
              }
              chain bypass-in {
                type filter hook input priority -1; policy accept;
                ip saddr 100.64.0.0/10   ct mark set 0x00000f41 meta mark set 0x6d6f6c65
                ip6 saddr fd7a:115c::/32 ct mark set 0x00000f41 meta mark set 0x6d6f6c65
                ip saddr 192.168.122.0/24 ct mark set 0x00000f41 meta mark set 0x6d6f6c65
              }
            '';
          };
        };
      };

      systemd.services = {
        tailscaled = {
          serviceConfig.ExecStartPost = pkgs.writeShellScript "tailscale-nft-cgroup" ''
            ${pkgs.nftables}/bin/nft add rule inet mullvad-tailscale bypass-out \
            socket cgroupv2 level 2 "system.slice/tailscaled.service" \
            ct mark set 0x00000f41 meta mark set 0x6d6f6c65
          '';
          after = [ "mullvad-daemon.service" ];
          wants = [ "mullvad-daemon.service" ];
          partOf = [ "nftables.service" ];
        };

        mullvad-daemon.postStart = ''
          while ! ${config.services.mullvad-vpn.package}/bin/mullvad status >/dev/null 2>&1; do sleep 1; done
          ${config.services.mullvad-vpn.package}/bin/mullvad auto-connect set on
        '';
      };
      systemd.tmpfiles.rules = [ "d /persist/etc/mullvad-vpn 0755 root root -" ];
      my.persistence.directories = [
        "/var/lib/mullvad-vpn"
        "/var/cache/mullvad-vpn"
      ];
    };
}
