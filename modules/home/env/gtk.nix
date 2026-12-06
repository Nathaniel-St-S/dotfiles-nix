_: {
  local.modules.gtk = {
    system = {

      programs.dconf.enable = true;
    };
    home =
      {
        lib,
        config,
        pkgs,
        osConfig,
        flakePath,
        ...
      }:
      let
        inherit (config.my.theme) cursor;
        inherit (config.my.theme.fonts) sans;
        hasPlasma = osConfig.services.desktopManager.plasma6.enable or false;
      in
      {
        home.packages = with pkgs; [
          adw-gtk3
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
            inherit (cursor) name size package;
          };
          font = {
            inherit (sans) name size;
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
          cursor-theme = cursor.name;
          cursor-size = cursor.size;
          color-scheme = "prefer-dark";
          font-name = "${sans.name} ${toString sans.size}";
        };

        qt = lib.mkIf (!hasPlasma) {
          enable = true;
          platformTheme.name = "gtk3";
          style = {
            package = pkgs.adwaita-qt;
            name = "adwaita-dark";
          };
        };

        home.sessionVariables = {
          GTK_THEME = "adw-gtk3-dark";
        }
        // lib.optionalAttrs (!hasPlasma) {
          QT_QPA_PLATFORMTHEME = "gtk3";
          QT_STYLE_OVERRIDE = "adwaita-dark";
        };
      };
  };
}
