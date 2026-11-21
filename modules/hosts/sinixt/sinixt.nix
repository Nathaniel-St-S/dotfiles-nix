{ inputs, self, ... }:
let
  p = self.profiles;
in
{
  flake.nixosConfigurations.sinixt = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };
    modules = [
      p.sinixt
      (
        { config, ... }:
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = {
              inherit inputs;
            };
            sharedModules = [
              inputs.nix-index-database.homeModules.nix-index
            ];
            users.${config.my.username} = {
              home = {
                username = config.my.username;
                homeDirectory = "/home/${config.my.username}";
                stateVersion = "25.11";
              };
              programs.home-manager.enable = true;
            };
          };
        }
      )
      {
        my.boot = {
          timeout = 0;
          silent = true;
          plymouth = {
            enable = true;
            theme = "hands-of-nix";
          };
          kernel = "cachyos";
        };
      }
      { my.disk.device = "/dev/disk/by-id/nvme-Sabrent_Rocket_4.0_1TB_0546070707F304005381"; }
      {
        networking.hostName = "sinixt";
        system.stateVersion = "25.11";
      }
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

          services.btrfs.autoScrub = {
            enable = true;
            fileSystems = [ "/data" ];
          };
        }
      )
    ];
  };
}
