_: {
  flake.modules.niri = {
    system = {
      programs.niri.enable = true;
      services = {
        udisks2.enable = true;
        gnome.gnome-keyring.enable = true;
      };
    };

    home =
      { pkgs, ... }:
      # let
      #   niri-generate-colors = pkgs.writeShellScriptBin "niri-generate-colors" ''
      #     set -euo pipefail
      #     log=/tmp/niri-colors.log
      #     echo "Generating niri colors at $(date)" >> "$log"
      #     if [ ! -f "$HOME/.cache/wal/colors.sh" ]; then
      #       echo "ERROR: ~/.cache/wal/colors.sh not found!" >> "$log"; exit 1
      #     fi
      #     set +u; source "$HOME/.cache/wal/colors.sh"; set -u
      #     cat > "$HOME/.config/niri/colors.kdl" << EOF
      #     // Auto-generated from pywal — $(date)
      #     layout {
      #       focus-ring {
      #         active-gradient from="''${color5}" to="''${color4}" angle=45;
      #         inactive-color "#505050"
      #       }
      #       border {
      #         active-gradient from="''${color5}" to="''${color4}" angle=45;
      #         inactive-color "#505050"
      #         urgent-color "#9b0000"
      #       }
      #     }
      #     recent-windows {
      #       highlight {
      #         active-color "''${color4}";
      #         urgent-color "''${color5}";
      #       }
      #     }
      #     EOF
      #     niri msg action reload-config 2>/dev/null || true
      #     echo "Niri colors written and config reloaded" >> "$log"
      #   '';
      # in
      {
        home.packages = with pkgs; [
          # awww
          xwayland-satellite
          # pywal
          # niri-generate-colors
        ];
        # colors.onReload = [ "niri-generate-colors" ];

        services.udiskie = {
          enable = true;
          settings.program_options.file_manager = "nautilus";
        };

        # my.persistence.files = [ ".config/niri/colors.kdl" ];

        xdg.configFile."niri/config.kdl".text = /* kdl */ ''
          include "startup.kdl"
          include "binds.kdl"
          // include "colors.kdl"
          include "noctalia.kdl"
          include "outputs.kdl"
          include "animations.kdl"
          include "rules.kdl"

          prefer-no-csd

          screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"

          gestures {
            hot-corners {
              off
            }
          }

          cursor {
            xcursor-theme "Bibata-Modern-Ice"
            xcursor-size 24

            hide-when-typing
            hide-after-inactive-ms 1000
          }

          overview {
            workspace-shadow {
              off
            }
          }

          input {
            keyboard {
              repeat-delay 400
              repeat-rate 150
              xkb {
              }

              numlock
            }

            touchpad {
              tap
              natural-scroll
            }

            mouse {
            }

            trackpoint {
            }

            touch {
              map-to-output "eDP-1"
            }

            warp-mouse-to-focus

            focus-follows-mouse max-scroll-amount="0%"
          }

          layout {

            gaps 2 

            center-focused-column "never"

            preset-column-widths {
              proportion 0.25
              proportion 0.5
              proportion 0.75
              proportion 1.0
            }

            background-color "transparent"

            default-column-width {}

            focus-ring {
              off

              width 2 
            }

            border {

              width 2 


            }

            shadow {
              softness 30

              spread 5

              offset x=0 y=5

              color "#0007"
            }

            struts {
            }
          }

          recent-windows {
            open-delay-ms 100

            highlight {
              padding 20
              corner-radius 4
            }

            previews {
              max-height 1080
              max-scale 0.75
            }

            binds {
              Alt+Tab         { next-window; }
              Alt+Shift+Tab   { previous-window; }
              Alt+grave       { next-window     filter="app-id"; }
              Alt+Shift+grave { previous-window filter="app-id"; }
            }
          }
        '';
      };
  };
}
