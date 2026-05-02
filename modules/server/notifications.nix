{ ... }:
{
  flake.nixosModules.server-notifications =
    {
      inputs,
      pkgs,
      config,
      ...
    }:
    {
      security.pam.services.sshd.rules.session.ssh-notify = {
        order = 12200;
        control = "optional";
        modulePath = "${pkgs.pam}/lib/security/pam_exec.so";
        args = [
          "${pkgs.writeShellScript "ssh-notify" ''
            ACTION="login"
            if [ "$PAM_TYPE" = "close_session" ]; then
              ACTION="logout"
            fi
            echo "$(${pkgs.coreutils}/bin/date -Iseconds)|$ACTION|$PAM_USER|$PAM_RHOST" >> /var/log/ssh-logins.log
          ''}"
          "quiet"
        ];
      };

      # Age/agenix configuration
      age = {
        identityPaths = [ "/root/.config/age/key.txt" ];
        secrets.server-gmail-app-password = {
          file = "${inputs.secrets}/server-gmail-app-password.age";
          owner = "root";
          group = "root";
          mode = "0400";
        };
      };

      environment.etc."msmtprc" = {
        text = ''
          defaults
          auth           on
          tls            on
          tls_trust_file /etc/ssl/certs/ca-bundle.crt
          logfile        /var/log/msmtp.log

          account        gmail
          host           smtp.gmail.com
          port           587
          from           nixoshomeservernc@gmail.com
          user           nixoshomeservernc@gmail.com
          passwordeval   "cat ${config.age.secrets.server-gmail-app-password.path}"

          account default : gmail
        '';
      };

      services.logrotate.settings.msmtp = {
        files = "/var/log/msmtp.log";
        frequency = "weekly";
        rotate = 4;
        compress = true;
      };

      systemd.services.lidarr.serviceConfig.UMask = "0002";

      # Update zfs path to work with nixos
      systemd.services.zfs-zed = {
        path = with pkgs; [
          zfs
          coreutils
          util-linux
          gawk
          gnugrep
          gnused
        ];
      };

      systemd.services.nixos-upgrade = {
        postStop = ''
          if [ "$SERVICE_RESULT" != "success" ]; then
            echo "Subject: NixOS Upgrade Failed on $(${pkgs.inetutils}/bin/hostname)

            NixOS automatic upgrade failed on $(date)
            Check logs with: journalctl -u nixos-upgrade" | \
            ${pkgs.msmtp}/bin/msmtp -a gmail savoury.nathaniel@gmail.com
          else
            echo "Subject: NixOS Upgrade Successful on $(${pkgs.inetutils}/bin/hostname)

            NixOS automatic upgrade completed successfully on $(date)" | \
            ${pkgs.msmtp}/bin/msmtp -a gmail savoury.nathaniel@gmail.com
          fi
        '';
      };

      # Email notification service template
      systemd.services."notify-email@" = {
        description = "Send email notification for %i";
        serviceConfig = {
          Type = "oneshot";
          Environment = "SERVICE=%i";
          ExecStart = pkgs.writeShellScript "notify-email" ''
            echo "Subject: Service Failed: $SERVICE on $(${pkgs.inetutils}/bin/hostname)

            Service $SERVICE has failed on $(date)
            Check status with: systemctl status $SERVICE
            Check logs with: journalctl -u $SERVICE" | \
            ${pkgs.msmtp}/bin/msmtp -a gmail savoury.nathaniel@gmail.com
          '';
        };
      };

      # Notify if any of the services stop working
      systemd.services.jellyfin.unitConfig.OnFailure = "notify-email@jellyfin.service";
      systemd.services.adguardhome.unitConfig.OnFailure = "notify-email@adguardhome.service";
      systemd.services.prometheus.unitConfig.OnFailure = "notify-email@prometheus.service";
      systemd.services.grafana.unitConfig.OnFailure = "notify-email@grafana.service";
      systemd.services."podman-navidrome".unitConfig.OnFailure = "notify-email@podman-navidrome.service";
      systemd.services."podman-jellyseerr".unitConfig.OnFailure =
        "notify-email@podman-jellyseerr.service";
      systemd.services."podman-kavita".unitConfig.OnFailure = "notify-email@podman-kavita.service";
      systemd.services.prowlarr.unitConfig.OnFailure = "notify-email@prowlarr.service";
      systemd.services."podman-flaresolverr".unitConfig.OnFailure =
        "notify-email@podman-flaresolverr.service";
      systemd.services."podman-homarr".unitConfig.OnFailure = "notify-email@podman-homarr.service";

      # Disk space monitoring
      systemd.timers.disk-space-check = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
        };
      };

      systemd.services.disk-space-check = {
        serviceConfig.Type = "oneshot";
        script = ''
          USAGE=$(${pkgs.zfs}/bin/zfs get -H -o value used tank | ${pkgs.gnused}/bin/sed 's/%//')
          THRESHOLD=80
          if [ "$USAGE" -gt "$THRESHOLD" ]; then
            echo "Subject: Disk Space Warning on $(${pkgs.inetutils}/bin/hostname)

            ZFS pool 'tank' is at ''${USAGE}% capacity
            Current usage: $(${pkgs.zfs}/bin/zfs list tank -o used,avail)" | \
            ${pkgs.msmtp}/bin/msmtp -a gmail savoury.nathaniel@gmail.com
          fi
        '';
      };

      # Container health monitoring
      systemd.timers.container-health-check = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "hourly";
          Persistent = true;
        };
      };

      systemd.services.container-health-check = {
        serviceConfig.Type = "oneshot";
        script = ''
          FAILED=""
          for container in jellyseerr kavita navidrome; do
            if ! ${pkgs.podman}/bin/podman ps --format "{{.Names}}" | ${pkgs.gnugrep}/bin/grep -q "^$container$"; then
              FAILED="$FAILED\n- $container"
            fi
          done

          if [ -n "$FAILED" ]; then
            echo -e "Subject: Container Health Alert on $(${pkgs.inetutils}/bin/hostname)

            The following containers are not running:$FAILED

            Check with: podman ps -a" | \
            ${pkgs.msmtp}/bin/msmtp -a gmail savoury.nathaniel@gmail.com
          fi
        '';
      };

      # Send email on ssh login & disconnect
      systemd.services.ssh-login-notify = {
        description = "Send SSH login notification email";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = pkgs.writeShellScript "send-ssh-notification" ''
            # Read the last login
            LAST_LOGIN=$(${pkgs.coreutils}/bin/tail -n 1 /var/log/ssh-logins.log)
            IFS='|' read -r TIMESTAMP ACTION USER HOST <<< "$LAST_LOGIN"

            # Check if it's a Tailscale IP (100.64.0.0/10)
            IS_TAILSCALE=false
            if echo "$HOST" | ${pkgs.gnugrep}/bin/grep -qE '^100\.(6[4-9]|[7-9][0-9]|1[0-1][0-9]|12[0-7])\.'; then
              IS_TAILSCALE=true
            fi

            # Check if it's a private IP
            IS_PRIVATE=false
            if echo "$HOST" | ${pkgs.gnugrep}/bin/grep -qE '^(10\.|172\.(1[6-9]|2[0-9]|3[01])\.|192\.168\.|100\.)'; then
              IS_PRIVATE=true
            fi

            # Get geolocation info only for public IPs
            LOCATION="Local Network"
            if [ "$IS_TAILSCALE" = true ]; then
              LOCATION="Tailscale VPN"
            elif [ "$IS_PRIVATE" = false ] && [ -n "$HOST" ] && [ "$HOST" != "unknown" ]; then
              GEOINFO=$(${pkgs.curl}/bin/curl -s "http://ip-api.com/json/$HOST?fields=status,country,regionName,city,isp" 2>/dev/null || echo "")
              if [ -n "$GEOINFO" ]; then
                STATUS=$(echo "$GEOINFO" | ${pkgs.jq}/bin/jq -r '.status // "fail"')
                if [ "$STATUS" = "success" ]; then
                  COUNTRY=$(echo "$GEOINFO" | ${pkgs.jq}/bin/jq -r '.country // "Unknown"')
                  REGION=$(echo "$GEOINFO" | ${pkgs.jq}/bin/jq -r '.regionName // ""')
                  CITY=$(echo "$GEOINFO" | ${pkgs.jq}/bin/jq -r '.city // ""')
                  ISP=$(echo "$GEOINFO" | ${pkgs.jq}/bin/jq -r '.isp // ""')
                  
                  LOCATION="$CITY, $REGION, $COUNTRY"
                  [ -n "$ISP" ] && LOCATION="$LOCATION (ISP: $ISP)"
                fi
              fi
            fi

            # Try to get client hostname via multiple methods
            HOSTNAME="Not available"
            if [ -n "$HOST" ]; then
              # If it's a Tailscale IP, query Tailscale status
              if [ "$IS_TAILSCALE" = true ]; then
                TS_INFO=$(${pkgs.tailscale}/bin/tailscale status --json 2>/dev/null \
                  | ${pkgs.jq}/bin/jq -r --arg ip "$HOST" '.Peer[] \
                  | select(.TailscaleIPs[]? == $ip) | .HostName')
                if [ -n "$TS_INFO" ] && [ "$TS_INFO" != "null" ]; then
                  HOSTNAME="$TS_INFO"
                else
                  # Try without --json for simpler parsing
                  TS_INFO=$(${pkgs.tailscale}/bin/tailscale status 2>/dev/null \
                    | ${pkgs.gnugrep}/bin/grep "$HOST" \
                    | ${pkgs.gawk}/bin/awk '{print $2}')
                  if [ -n "$TS_INFO" ]; then
                    HOSTNAME="$TS_INFO"
                  fi
                fi
              else
                # Try reverse DNS with timeout
                REVERSE=$(${pkgs.coreutils}/bin/timeout 2 ${pkgs.dnsutils}/bin/host "$HOST" 2>/dev/null \
                  | ${pkgs.gnugrep}/bin/grep "domain name pointer" \
                  | ${pkgs.gawk}/bin/awk '{print $NF}' \
                  | ${pkgs.gnused}/bin/sed 's/\.$//' \
                  | head -n1)
                
                if [ -n "$REVERSE" ] && [ "$REVERSE" != "Host" ]; then
                  HOSTNAME="$REVERSE"
                else
                  # Try getent
                  REVERSE=$(${pkgs.coreutils}/bin/timeout 2 ${pkgs.glibc.bin}/bin/getent hosts "$HOST" 2>/dev/null \
                    | ${pkgs.gawk}/bin/awk '{print $2}')
                  if [ -n "$REVERSE" ]; then
                    HOSTNAME="$REVERSE"
                  else
                    # Try mDNS (Avahi)
                    MDNS=$(${pkgs.coreutils}/bin/timeout 2 ${pkgs.avahi}/bin/avahi-resolve-address "$HOST" 2>/dev/null \
                      | ${pkgs.gawk}/bin/awk '{print $2}')
                    if [ -n "$MDNS" ]; then
                      MAC=""
                      if [ "$IS_PRIVATE" = true ]; then
                        MAC=$(${pkgs.iproute2}/bin/ip neigh show "$HOST" 2>/dev/null \
                          | ${pkgs.gawk}/bin/awk '{print $5}' \
                          | ${pkgs.gnugrep}/bin/grep -E '^([0-9a-f]{2}:){5}[0-9a-f]{2}' \
                          | head -n1)
                      fi
                      CLEAN_HOSTNAME=$(echo "$MDNS" | ${pkgs.gnused}/bin/sed 's/\.local$//')
                      HOSTNAME="$CLEAN_HOSTNAME (MAC: $MAC)"
                    else
                      # Try ARP cache to get MAC, then look up vendor
                      MAC=$(${pkgs.iproute2}/bin/ip neigh show "$HOST" 2>/dev/null \
                        | ${pkgs.gawk}/bin/awk '{print $5}' \
                        | head -n1)
                      if [ -n "$MAC" ] && [ "$MAC" != "FAILED" ]; then
                        # Get vendor from MAC address (first 3 octets)
                        VENDOR_PREFIX=$(echo "$MAC" | ${pkgs.gnused}/bin/sed 's/://g' \
                          | ${pkgs.coreutils}/bin/cut -c1-6 \
                          | ${pkgs.coreutils}/bin/tr '[:lower:]' '[:upper:]')
                        
                        # Try to get hostname via nmblookup (NetBIOS) if available
                        if command -v ${pkgs.samba}/bin/nmblookup >/dev/null 2>&1; then
                          NETBIOS=$(${pkgs.coreutils}/bin/timeout 2 ${pkgs.samba}/bin/nmblookup -A "$HOST" 2>/dev/null \
                            | ${pkgs.gnugrep}/bin/grep '<00>' \
                            | ${pkgs.gnugrep}/bin/grep -v 'GROUP' \
                            | ${pkgs.gawk}/bin/awk '{print $1}' | head -n1)
                          if [ -n "$NETBIOS" ]; then
                            HOSTNAME="$NETBIOS (MAC: $MAC)"
                          else
                            HOSTNAME="Unknown device (MAC: $MAC)"
                          fi
                        else
                          HOSTNAME="Unknown device (MAC: $MAC)"
                        fi
                      fi
                    fi
                  fi
                fi
              fi
            fi

            # Send email
            echo "Subject: SSH $ACTION on $(${pkgs.inetutils}/bin/hostname)

            User:       $USER
            Action:     $ACTION
            IP Address: $HOST
            Hostname:   $HOSTNAME
            Location:   $LOCATION
            Time:       $TIMESTAMP" | ${pkgs.msmtp}/bin/msmtp -a gmail savoury.nathaniel@gmail.com
          '';
        };
      };

      # Watch the ssh log file and trigger notifications
      systemd.paths.ssh-login-notify = {
        description = "Watch for SSH logins";
        wantedBy = [ "multi-user.target" ];
        pathConfig = {
          PathChanged = "/var/log/ssh-logins.log";
          Unit = "ssh-login-notify.service";
        };
      };
    };
}
