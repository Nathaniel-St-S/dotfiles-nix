_: {
  local.modules.mullvad.system =
    { pkgs, config, ... }:
    let
      tailscaleNftUpdate = pkgs.writeShellScript "tailscale-nft-cgroup" ''
        ${pkgs.nftables}/bin/nft -f - <<'EOF'
        flush chain inet mullvad-tailscale tailscaled-cgroup
        add rule inet mullvad-tailscale tailscaled-cgroup socket cgroupv2 level 2 "system.slice/tailscaled.service" ct mark set 0x00000f41 meta mark set 0x6d6f6c65
        EOF
      '';
    in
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
              chain tailscaled-cgroup {
              }
              chain bypass-out {
                type route hook output priority -1; policy accept;
                jump tailscaled-cgroup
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
          serviceConfig = {
            ExecStartPost = tailscaleNftUpdate;
            ExecStopPost = "-${pkgs.nftables}/bin/nft flush chain inet mullvad-tailscale tailscaled-cgroup";
          };
          after = [
            "nftables.service"
            "mullvad-daemon.service"
          ];
          wants = [ "mullvad-daemon.service" ];
          partOf = [ "nftables.service" ];
        };

        mullvad-daemon.postStart = ''
          i=0
          while [ "$i" -lt 30 ]; do
            if ${config.services.mullvad-vpn.package}/bin/mullvad status >/dev/null 2>&1; then
              ${config.services.mullvad-vpn.package}/bin/mullvad auto-connect set on
              exit 0
            fi
            sleep 1
            i=$((i + 1))
          done
          echo "mullvad-daemon not ready after 30s; skipping auto-connect" >&2
        '';
      };

      systemd.tmpfiles.rules = [ "d /persist/etc/mullvad-vpn 0755 root root -" ];
      my.persistence.directories = [
        "/var/lib/mullvad-vpn"
        "/var/cache/mullvad-vpn"
      ];
    };
}
