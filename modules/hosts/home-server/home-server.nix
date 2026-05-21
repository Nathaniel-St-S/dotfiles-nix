{
  inputs,
  self,
  pkgs,
  ...
}:
let
  username = "nathaniels";
  n = self.nixosModules;
  h = self.homeManagerModules;
  p = self.profiles;
in
{
  flake.nixosConfigurations.home-server = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };
    modules = [
      self.hardware.HP-ProDesk-600-G1-SFF-V3
      p.home-server
      ./_services.nix
      ./_containers.nix

      {
        users.groups.admins = { };
        users.users.nathaniels = {
          isNormalUser = true;
          extraGroups = [
            "wheel"
            "admins"
            "lidarr"
          ];
          openssh.authorizedKeys.keys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINiXoh2BrTzjZZLCbyCMEOC0qBLs54hd6y4v4lIxfolU savoury.nathaniel@gmail.com"
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP8Jt519Su1Eu/JNwrdt2rFz/eyQpwNAdhvMJW8V6V2l savoury.nathaniel@gmail.com"
          ];
          packages = with pkgs; [ neovim ];
        };
      }
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "backup";
          extraSpecialArgs = {
            inherit inputs;
            username = username;
          };
          sharedModules = [
            inputs.nix-index-database.homeModules.nix-index
          ];
          users.${username} = {
            home.username = username;
            home.homeDirectory = "/home/${username}";
            home.stateVersion = "25.11";
            programs.home-manager.enable = true;
          };
        };
      }
      {
        my.boot = {
          bootloader = "grub";
          kernel = "xanmod";
        };
      }
      {
        boot = {
          supportedFilesystems = [ "zfs" ];
          kernelModules = [ "kvm-intel" ];
        };
        hardware = {
          cpu.intel.updateMicrocode = true;
        };
      }
      {
        my.flakePath = "/srv/server-config";
        my.packageSet = "server";
        my.username = username;
        system.stateVersion = "25.11";
      }
      {
        networking = {
          hostName = "home-server";
          hostId = "0badf00d";

          dhcpcd.enable = false;
          interfaces.eno1 = {
            useDHCP = false;
            ipv4.addresses = [
              {
                address = "192.168.0.11";
                prefixLength = 24;
              }
            ];
          };

          defaultGateway = "192.168.0.1";
          nameservers = [
            "1.1.1.1"
            "8.8.8.8"
          ];

          firewall = {
            enable = true;
            allowedUDPPorts = [ 53 ];
            allowedTCPPorts = [
              53
              2227
              3000
              3001
              4533
              7575
              8191
              8686
              9090
              9091
              9696
            ];

            trustedInterfaces = [ "tailscale0" ];
            interfaces.tailscale0.allowedTCPPorts = [ 2227 ];
          };
        };
        time.timeZone = "America/New_York";
      }
      {
        # List specific systemd rules and ACLs
        systemd.tmpfiles.rules = [
          # ZFS log file
          "f /var/log/zed.debug.log 0644 root root -"

          # Create directories with base permissions
          "d /srv/server-config 0775 nathaniels admins -"
          "d /srv/media 0755 root root -"
          "d /srv/media/shows 0755 root root -"
          "d /srv/media/movies 0755 root root -"
          "d /srv/media/music 0755 root root -" # music library
          "d /srv/media/.incomplete 0755 transmission transmission -" # transmission inclomplete directory
          "d /srv/media/downloads 0755 transmission transmission -"
          "d /srv/media/downloads/lidarr 0755 transmission transmission -"
          "d /var/lib/jellyseerr 0755 1000 1000 -" # jellyseerr media request directory
          "d /var/lib/navidrome 0755 nathaniels users -" # navidrome music service
          "d /var/lib/kavita 0755 1000 1000 -" # kavita media library
          "d /var/lib/homarr 0755 root root -" # homar dashboard
          "d /var/lib/homarr/configs 0755 root root -"
          "d /var/lib/homarr/icons 0755 root root -"
          "d /var/lib/homarr/data 0755 root root -"
          # "d /var/lib/home-assistant 0755 nathaniels users -"
          # "d /var/lib/open-webui 0755 root root -" # Web interface for Ollama

          # give admins full read/write/execute for server cconfig
          "a+ /srv/server-config - - - - group:admins:rwx"
          "A+ /srv/server-config - - - - group:admins:rwx"

          # Give admins group full read/write/execute permissions for movies & shows
          "a+ /srv/media - - - - group:admins:rwx"
          "a+ /srv/media/shows - - - - group:admins:rwx"
          "a+ /srv/media/movies - - - - group:admins:rwx"

          # Give jellyfin group read/execute only for movies & shows
          "a+ /srv/media - - - - group:jellyfin:rx"
          "a+ /srv/media/shows - - - - group:jellyfin:rx"
          "a+ /srv/media/movies - - - - group:jellyfin:rx"

          # Give lidarr group read/write/execute for music
          "a+ /srv/media/music - - - - group:lidarr:rwx"
          "a+ /srv/media/downloads - - - - group:lidarr:rwx"
          "a+ /srv/media/downloads/lidarr - - - - group:lidarr:rwx"

          # Give transmission group read/write/execute for music
          "a+ /srv/media/music - - - - group:transmission:rwx"

          "a+ /srv/media/music - - - - user:nathaniels:rwx"

          # ACL MASK
          "a+ /srv/media - - - - mask::rwx"
          "a+ /srv/media/shows - - - - mask::rwx"
          "a+ /srv/media/movies - - - - mask::rwx"

          # DEFAULT ACLs (inheritance!)
          "A+ /srv/media - - - - group:admins:rwx"
          "A+ /srv/media - - - - group:jellyfin:rx"
          "A+ /srv/media - - - - mask::rwx"

          "A+ /srv/media/movies - - - - group:admins:rwx"
          "A+ /srv/media/movies - - - - group:jellyfin:rx"
          "A+ /srv/media/movies - - - - mask::rwx"

          "A+ /srv/media/shows - - - - group:admins:rwx"
          "A+ /srv/media/shows - - - - group:jellyfin:rx"
          "A+ /srv/media/shows - - - - mask::rwx"

          "A+ /srv/media/music - - - - group:admins:rwx"
          "A+ /srv/media/music - - - - group:lidarr:rwx"
          "A+ /srv/media/music - - - - user:nathaniels:rwx"
          "A+ /srv/media/music - - - - group:transmission:rwx"
          "A+ /srv/media/music - - - - mask::rwx"

          "A+ /srv/media/downloads - - - - group:lidarr:rwx"
          "A+ /srv/media/downloads/lidarr - - - - group:lidarr:rwx"
        ];
      }
    ];
  };
}
