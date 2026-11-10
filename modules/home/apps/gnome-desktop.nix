_: {
  flake.modules.gnome-desktop = {
    system = {
      services.desktopManager.gnome.enable = true;
      services.gnome.gnome-keyring.enable = true;
      security.pam.services.greetd.enableGnomeKeyring = true;

      my.persistence.directories = [
        "/var/lib/AccountsService/"
        "/var/lib/gdm"
      ];
    };

    home = {
      my.persistence.directories = [
        ".local/share/keyrings"
        ".local/share/gnome-shell"
        ".local/share/tracker3"
        ".config/dconf"
        ".config/monitors.xml"
        ".config/gnome-initial-setup-done"
        ".cache/tracker3"
      ];
    };
  };
}
