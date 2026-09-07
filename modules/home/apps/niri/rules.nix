_: {
  flake.modules.niri.home = {
    xdg.configFile."niri/rules.kdl".text = /* kdl */ ''
      window-rule {
        geometry-corner-radius 4 
        clip-to-geometry true
      }

      window-rule {
        match app-id=r#"^popup.term$"#
        open-floating true
        default-column-width { proportion 0.8; }
        default-window-height { proportion 0.8; }
        draw-border-with-background false
      }

      window-rule {
        match app-id=r#"^popup-term$"#
        open-floating true
        default-column-width { proportion 0.8; }
        default-window-height { proportion 0.8; }
        draw-border-with-background false
      }

      window-rule {
        match app-id=r#"^kitty$"#
        default-column-width { proportion 1.0; }
        background-effect {
          blur true
        }
      }

      window-rule {
        match app-id=r#"^com.mitchellh.ghostty$"#
        default-column-width { proportion 1.0; }
        background-effect {
          blur true
        }
      }

      window-rule {
        match app-id=r#"^zen-beta$"#
        default-column-width { proportion 1.0; }
      }

      window-rule {
        match app-id=r#"^org.gnome.Nautilus$"#
        default-column-width { proportion 1.0; }
      }

      window-rule {
        match app-id=r#"^system-config-printer$"#
        default-column-width { proportion 1.0; }
      }

      window-rule {
        match title="obsidian"
        default-column-width { proportion 1.0; }
      }

      window-rule {
        match app-id=r#"^spotify$"#
        default-column-width { proportion 1.0; }
      }

      window-rule {
        match app-id=r#"^vesktop$"#
        default-column-width { proportion 1.0; }
      }

      layer-rule {
        match namespace="^awww-daemon$"
        place-within-backdrop true
      }

      layer-rule {
        match namespace="^noctalia-wallpaper"
        place-within-backdrop true
      }
    '';
  };
}
