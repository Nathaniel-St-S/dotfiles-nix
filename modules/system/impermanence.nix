{ inputs, ... }:
{
  flake.nixosModules.impermanence =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      imports = [ inputs.impermanence.nixosModules.impermanence ];

      fileSystems."/persist".neededForBoot = true;
      programs.fuse.userAllowOther = true;

      age.identityPaths = [ "/persist/etc/age/key.txt" ];

      systemd.tmpfiles.rules = [
        "f /persist/etc/ssh/ssh_host_ed25519_key     0600 root root -"
        "f /persist/etc/ssh/ssh_host_ed25519_key.pub 0644 root root -"
        "f /persist/etc/ssh/ssh_host_rsa_key         0600 root root -"
        "f /persist/etc/ssh/ssh_host_rsa_key.pub     0644 root root -"
        "d /persist/home/${username}                  0700 ${username} users -"
        "d /persist/home/${username}/.ssh             0700 ${username} users -"
      ];

      environment.persistence."/persist" = {
        hideMounts = true;
        directories = [
          "/var/db/sudo"
          "/var/lib/nixos"
          "/var/lib/systemd/backlight"
          "/var/lib/systemd/coredump"
          "/var/log"
        ]
        ++ config.persist.system.directories;

        files = [
          "/etc/machine-id"
          "/etc/ssh/ssh_host_ed25519_key"
          "/etc/ssh/ssh_host_ed25519_key.pub"
          "/etc/ssh/ssh_host_rsa_key"
          "/etc/ssh/ssh_host_rsa_key.pub"
        ]
        ++ config.persist.system.files;

        users.${username} = {
          directories = [
            "dotfiles"
            "Downloads"
            "Documents"
            "Pictures"
            {
              directory = ".ssh";
              mode = "0700";
            }
            ".local/share/calcurse"
            ".local/share/racket"
            ".local/state/wireplumber"
            ".config/waypaper"
            ".config/racket"
            ".cache/waypaper"
            ".cache/racket"
            ".cache/wal"
            ".cache/awww"
          ]
          ++ config.persist.home.directories;

          files = config.persist.home.files;
        };
      };
    };
}
