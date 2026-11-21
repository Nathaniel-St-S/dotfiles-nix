_: {
  flake.modules.gnome-desktop = { lib, ... }: {
    system = {
      services.desktopManager.gnome.enable = true;
      services.gnome.gnome-keyring.enable = true;
      services.colord.enable = lib.mkForce false;
      security.pam.services.greetd.enableGnomeKeyring = true;

      my.persistence.directories = [
        "/var/lib/AccountsService/"
        "/var/lib/gdm"
      ];
    };

    home = { pkgs, ... }: {
      home.packages = with pkgs; [
        gnomeExtensions.clipboard-indicator
      ];

      dconf.settings = {
        "org/gnome/shell/keybindings" = {
          toggle-overview = [ "<Super>o" ];
          toggle-message-tray = [ "<Super>n" ];
          focus-active-notification = [ "<Shift><Super>n" ];
        };

        "org/gnome/shell" = {
          disable-user-extensions = false;
          enabled-extensions = [ "clipboard-indicator@tudmotu.com" ];
        };

        "org/gnome/shell/extensions/clipboard-indicator" = {
          toggle-menu = [ "<Super>v" ];
        };
      };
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
