_: {
  local.hosts.turnix = {
    stateVersion = "26.05";
    disk = "/dev/disk/by-id/nvme-Sandisk_Optimus_5100_1TB_26463X803760";
    kernel = "latest";
    facterReport = ./facter.json;

    profiles = [
      "shell"
      "graphical"
      "workstation"
      "laptop"
    ];
    modules = [
      "fingerprint" # [TODO] Fix this module in opt when the patch is merged.
    ];

    extraModules = [
      (
        { config, ... }:
        let
          username = config.my.username;
        in
        {
          systemd.services.init-data-dir = {
            description = "Create /data user directory";
            wantedBy = [ "multi-user.target" ];
            after = [ "data.mount" ];
            requires = [ "data.mount" ];
            serviceConfig.Type = "oneshot";
            script = ''
              mkdir -p /data/${username}
              chown ${username}:users /data/${username}
              chmod 0700 /data/${username}
              ln -sfn /data/${username}/ /home/${username}/data
            '';
          };

          my.btrfsBackups.extraBackupDirs = [ "/data/backups/${config.networking.hostName}" ];

          services.btrfs.autoScrub = {
            enable = true;
            fileSystems = [ "/data" ];
          };
        }

      )
      ({ config, ... }: {
        my.disk.encrypt = true;
        security.pam.services = {
          sddm = {
            fprintAuth = config.my.disk.encrypt;
            rules.auth.fprintd.order = config.security.pam.services.sddm.rules.auth.unix.order + 10;
          };
          login = {
            fprintAuth = config.my.disk.encrypt;
            rules.auth.fprintd.order = config.security.pam.services.login.rules.auth.unix.order + 10;
          };
        };
      })
      {
        nix.settings = {
          max-jobs = 2;
          cores = 8;
        };
        nix.daemonCPUSchedPolicy = "idle";
        zramSwap.memoryPercent = 100;
        systemd.services.nix-daemon.serviceConfig = {
          MemoryHigh = "9G";
          MemoryMax = "11G";
        };
      }
    ];

    homeModules = [
      # {
      #   my.niri.outputs."eDP-1" = {
      #     scale = 1.333;
      #     vrr = true;
      #   };
      # }

      {
        my.umbriel.outputs."eDP-1" = {
          scale = 1.333;
          vrr = "always";
        };
      }

      # {
      #   my.mango.outputs."eDP-1" = {
      #     scale = 1.333;
      #     vrr = true;
      #   };
      # }

      { my.defaults.fileManager = "luciole"; }
      { my.persistence.directories = [ ".local/share/keyrings" ]; }

    ];
  };
}
