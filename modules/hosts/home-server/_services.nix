{ pkgs, ... }:
{
  # List services that you want to enable:

  services = {

    # Add ZFS support
    zfs = {
      trim.enable = true;
      zed = {
        enableMail = true;
        settings = {
          ZED_DEBUG_LOG = "/var/log/zed.debug.log";
          ZED_EMAIL_ADDR = ["savoury.nathaniel@gmail.com"];
          ZED_EMAIL_PROG = "${pkgs.msmtp}/bin/msmtp";
          ZED_EMAIL_OPTS = "-a gmail @ADDRESS@";
          
          # Email on these events:
          ZED_NOTIFY_VERBOSE = true;
          ZED_NOTIFY_DATA = true;        # Data errors
          ZED_NOTIFY_IO_ERRORS = 10;     # After 10 I/O errors
          ZED_NOTIFY_POOL_SCRUB = true;  # Notify after scrubs
        };
      };
      autoSnapshot = {
        enable = true;
        frequent = 4;
	      hourly = 24;
	      daily = 7;
	      weekly = 4;
	      monthly = 3;
      };
      autoScrub = {
        enable = true;
        interval = "monthly";
      };
    };

    # SMART disk monitoring
    smartd = {
      enable = true;
      notifications = {
        mail = {
          enable = true;
          sender = "nixoshomeservernc@gmail.com";
          recipient = "savoury.nathaniel@gmail.com";
          mailer = "${pkgs.msmtp}/bin/msmtp";
        };
      };
    };

    # System stats monitoring
    prometheus = {
      enable = true;
      port = 9091;
      exporters = {
        node = {
          enable = true;
          enabledCollectors = [ "systemd" ];
          port = 9100;
        };
      };

      scrapeConfigs = [
        {
          job_name = "home-server";
          static_configs = [{
            targets = [ "localhost:9100" ];
          }];
        }
      ];
    };

    # Pretty looking graphs
    grafana = {
      enable = true;
      settings = {
        server = {
          http_port = 3001;
          http_addr = "0.0.0.0";
          domain = "home-server";
        };
        security = {
          admin_user = "admin";
          admin_password = "changeme";
        };
      };
      provision = {
        enable = true;
        datasources.settings.datasources = [
          {
            name = "Prometheus";
            type = "prometheus";
            url = "http://localhost:9091";
            isDefault = true;
          }
        ];
      };
    };

    # Enable the OpenSSH daemon.
    openssh = {
      enable = true;
      allowSFTP = true;
      ports = [2227];
      authorizedKeysInHomedir = true;
      settings = {
        PasswordAuthentication = false;
        PermitEmptyPasswords = false;
        PubkeyAuthentication = true;
        PermitRootLogin = "no";
        LoginGraceTime = 30;

        KbdInteractiveAuthentication = false;
        ChallengeResponseAuthentication = "no";
        Compression = true;

        X11Forwarding = false;
        AllowTCPForwarding = "no";
        AllowUsers = ["nathaniels"];

        MaxAuthTries = 3;
        MaxSessions = 10;
        ClientAliveInterval = 120;
        ClientAliveCountMax = 10;
      };
    };

    # Tailscale VPN
    tailscale.enable = true;

    # Fail2ban (idk what it actually does, they just say it's good for security)
    fail2ban = {
      enable = true;
      maxretry = 3;
      ignoreIP = [
        "127.0.0.1/8"
        "192.168.0.0/24"
        "192.168.1.0/24"
        "100.64.0.0/10"
      ];
      jails.sshd.settings = {
        enabled = true;
        port = 2227;
        action = "%(action_mw)s";
      };
    };

    # Endlessh
    endlessh = {
      enable = true;
      port = 22;
      openFirewall = true;
    };

    # Jellyfin media server
    jellyfin = {
      enable = true;
      openFirewall = true;
      user = "jellyfin";
      group = "jellyfin";
    };

    # Lidarr
    # lidarr = {
    #   enable = true;
    #   openFirewall = true;
    #   user = "lidarr";
    #   group = "lidarr";
    # };

    # transmission = {
    #   enable = true;
    #   openFirewall = true;
    #   settings = {
    #     download-dir = "/srv/media/downloads";
    #     incomplete-dir = "/srv/media/.incomplete";
    #
    #     rpc-bind-address = "0.0.0.0";
    #     rpc-port = 9090;
    #     rpc-whitelist-enabled = false;
    #     rpc-host-whitelist-enabled = false;
    #
    #     rpc-authentication-required = true;
    #     rpc-username = "transmission";
    #     rpc-password = "iguessthis";
    #
    #     download-queue-enabled = true;
    #     download-queue-size = 5;
    #     speed-limit-down-enabled = false;
    #     speed-limit-up-enabled = false;
    #     upload-slots-per-torrent = 14;
    #   };
    # };

    # prowlarr = {
    #   enable = true;
    #   openFirewall = true;
    # };

    avahi = {
      enable = true;
      nssmdns4 = true;
    };

    # Adgaurd to replace pihole
    adguardhome = {
      enable = true;
      openFirewall = true;
      port = 3000;
      settings = {
        dns = {
          bind_hosts = [ 
          "192.168.0.11"
          "127.0.0.1"
           ];
          port = 53;
        };
      };
    };
  };
}
