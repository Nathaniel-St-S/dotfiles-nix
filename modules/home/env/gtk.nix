_: {
  flake.modules.gtk.home =
    {
      config,
      pkgs,
      flakePath,
      ...
    }:
    {
      home.packages = with pkgs; [
        adw-gtk3 # GTK3 backport of libadwaita
        kora-icon-theme
        adwaita-qt
      ];

      gtk = {
        enable = true;

        theme = {
          name = "adw-gtk3-dark";
          package = pkgs.adw-gtk3;
        };
        iconTheme = {
          name = "kora";
          package = pkgs.kora-icon-theme;
        };
        cursorTheme = {
          name = "Bibata-Modern-Ice";
          size = 24;
        };
        font = {
          name = "Rubik";
          size = 11;
        };

        # I'm so glad I found this. This one fucking line solves the entire problem I was having with gtk.
        # Fuck nix and their awful ass documentation
        gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";

        gtk3 = {
          extraConfig = {
            gtk-application-prefer-dark-theme = 1;
            gtk-decoration-layout = "close,maximize,minimize:menu";
          };
          bookmarks = [
            "file://${config.home.homeDirectory}/Documents"
            "file://${config.home.homeDirectory}/Downloads"
            "file://${config.home.homeDirectory}/Projects"
            "file://${flakePath} Dotfiles"
            "file:/// Root"
          ];
        };
        gtk4 = {
          theme = null;
          extraConfig = {
            gtk-application-prefer-dark-theme = 1;
          };
        };
      };

      dconf.settings."org/gnome/desktop/interface" = {
        gtk-theme = "adw-gtk3-dark";
        icon-theme = "kora";
        cursor-theme = "Bibata-Modern-Ice";
        cursor-size = 24;
        color-scheme = "prefer-dark";
        font-name = "Rubik 11";
      };
      qt = {
        enable = true;
        platformTheme.name = "gtk3";
        style = {
          package = pkgs.adwaita-qt;
          name = "adwaita-dark";
        };
      };
      home.sessionVariables = {
        GTK_THEME = "adw-gtk3-dark";
        QT_QPA_PLATFORMTHEME = "gtk3";
        QT_STYLE_OVERRIDE = "adwaita-dark";
      };
    };
}
