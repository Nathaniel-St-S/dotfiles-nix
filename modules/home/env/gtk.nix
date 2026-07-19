_: {
  flake.modules.gtk.home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        adw-gtk3 # GTK3 backport of libadwaita
        kora-icon-theme
        adwaita-qt
      ];

      /*
        If is use the nixos option for this it makes a ~/.gtk3 file or whatever.
        it's annoying that not everything respects xdg base directory paths :(
        we finally got firefox too.
      */
      xdg.configFile."gtk-3.0/settings.ini".text = /* ini */ ''
        [Settings]
        gtk-theme-name=adw-gtk3-dark
        gtk-icon-theme-name=kora
        gtk-cursor-theme-name=Bibata-Modern-Ice
        gtk-cursor-theme-size=24
        gtk-font-name=Rubik 11
        gtk-application-prefer-dark-theme=1
        gtk-decoration-layout=close,maximize,minimize:menu
      '';

      # Same with this.
      xdg.configFile."gtk-4.0/settings.ini".text = /* ini */ ''
        [Settings]
        gtk-theme-name=adw-gtk3-dark
        gtk-icon-theme-name=kora
        gtk-cursor-theme-name=Bibata-Modern-Ice
        gtk-cursor-theme-size=24
        gtk-font-name=Rubik 11
        gtk-application-prefer-dark-theme=1
      '';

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
