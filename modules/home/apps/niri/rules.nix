_: {
  flake.modules.niri.home = {
    xdg.configFile."niri/rules.kdl".text = /* kdl */ ''
      window-rule {
        geometry-corner-radius 4 
        clip-to-geometry true
      }

      window-rule {
          match is-window-cast-target=true

          focus-ring {
              active-color "#fc8427"
              inactive-color "#ff9f60"
          }

          border {
              inactive-color "#ff9f60"
          }

          shadow {
              color "#ff9f60"
          }

          tab-indicator {
              active-color "#fc8427"
              inactive-color "#ff9f60"
          }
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

      // window-rule {
      //   match app-id=r#"^org.gnome.Nautilus$"#
      //   default-column-width { proportion 1.0; }
      // }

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

      window-rule {
        match app-id="dev.noctalia.Noctalia"
        open-floating true
        default-column-width { fixed 1080; }
        default-window-height { fixed 920; }
      }

      layer-rule {
        match namespace="^awww-daemon$"
        place-within-backdrop true
      }

      layer-rule {
        match namespace="^noctalia-wallpaper"
        place-within-backdrop true
      }

      debug {
        // Allows notification actions and window activation from Noctalia.
        honor-xdg-activation-with-invalid-serial
      }
    '';
  };
}
