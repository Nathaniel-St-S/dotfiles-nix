_: {
  local.hosts.sinixt = {
    stateVersion = "25.11";
    disk = "/dev/disk/by-id/nvme-Sabrent_Rocket_4.0_1TB_0546070707F304005381";
    kernel = "cachyos";
    facterReport = ./facter.json;

    profiles = [
      "shell"
      "graphical"
      "workstation"
    ];
    modules = [
      "vesktop"
      "niri"
      "cachyos"
      "obs"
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
    ];

    homeModules = [

      {
        my.umbriel.outputs."DP-3" = {
          vrr = "always";
        };
      }

      { my.defaults.fileManager = "luciole"; }

    ];
  };
}
