{ config, ... }:
let
  username = config.my.username;
in
{
  flake.modules.nixos.impermanence =
    { ... }:
    {
      environment.persistence."/persist" = {
        hideMounts = true;
        directories = [
          "/etc/mullvad-vpn"
          "/etc/NetworkManager/system-connections"
          "/var/db/sudo"
          "/var/lib/bluetooth"
          "/var/lib/mullvad-vpn"
          "/var/lib/nixos"
          "/var/lib/systemd/backlight"
          "/var/lib/systemd/coredump"
          "/var/lib/tailscale"
          "/var/log"
        ];
        files = [
          "/etc/machine-id"
          "/etc/ssh/ssh_host_ed25519_key"
          "/etc/ssh/ssh_host_ed25519_key.pub"
          "/etc/ssh/ssh_host_rsa_key"
          "/etc/ssh/ssh_host_rsa_key.pub"
        ];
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
            ".local/share/zoxide"
            ".local/share/calcurse"
            ".local/share/sioyek"
            ".local/share/nvim"
            ".local/share/racket"
            ".local/share/zen"
            ".local/state/wireplumber"
            ".local/state/nvim"
            ".config/waypaper"
            ".config/spotify"
            ".config/racket"
            ".config/niri"
            ".config/zen"
            ".cache/waypaper"
            ".cache/spotify"
            ".cache/racket"
            ".cache/wal"
            ".cache/zen"
            ".cache/swww"
          ];
          files = [
            ".config/zsh/.zsh_history"
            ".config/nushell/history.sqlite3"
          ];
        };
      };

      age.identityPaths = [ "/persist/etc/age/key.txt" ];

      systemd.tmpfiles.rules = [
        "f /persist/etc/ssh/ssh_host_ed25519_key     0600 root root -"
        "f /persist/etc/ssh/ssh_host_ed25519_key.pub 0644 root root -"
        "f /persist/etc/ssh/ssh_host_rsa_key         0600 root root -"
        "f /persist/etc/ssh/ssh_host_rsa_key.pub     0644 root root -"
        "d /persist/home/${username}                  0700 ${username} users -"
        "d /persist/home/${username}/.ssh             0700 ${username} users -"
      ];
    };
}
