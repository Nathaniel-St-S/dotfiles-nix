{ ... }:
{

  flake.modules.nixos.niri = {
    programs.niri.enable = true;
    services.seatd.enable = true;
    services.udisks2.enable = true;
  };

  flake.modules.homeManager.niri =
    { pkgs, ... }:
    let
      cursor-clip = pkgs.rustPlatform.buildRustPackage {
        pname = "cursor-clip";
        version = "unstable-2025-03-24";

        src = pkgs.fetchFromGitHub {
          owner = "Sirulex";
          repo = "cursor-clip";
          rev = "8efff31d78744bcff67c0dafc63601b32af3a6c6";
          hash = "sha256-yrqp0lqFtoWEb7FVIAJ6I3Edc4M8h3gSIoJT7ti2hKM=";
        };

        cargoHash = "sha256-nIbrapOUcTsHSn1nxEZtzSdDzPzIVuslri7Va94slOE=";

        nativeBuildInputs = with pkgs; [
          pkg-config
          wrapGAppsHook4
        ];

        buildInputs = with pkgs; [
          gtk4
          libadwaita
          gtk4-layer-shell
          glib
        ];

        meta = {
          description = "GTK4 clipboard manager with dynamic cursor positioning";
          homepage = "https://github.com/Sirulex/cursor-clip";
          license = pkgs.lib.licenses.gpl3Only;
          platforms = pkgs.lib.platforms.linux;
        };
      };

      niri-generate-colors = pkgs.writeShellScriptBin "niri-generate-colors" ''
        set -euo pipefail
        log=/tmp/niri-colors.log
        echo "Generating niri colors at $(date)" >> "$log"

        if [ ! -f "$HOME/.cache/wal/colors.sh" ]; then
          echo "ERROR: ~/.cache/wal/colors.sh not found!" >> "$log"
          exit 1
        fi

        set +u
        source "$HOME/.cache/wal/colors.sh"
        set -u
        echo "Pywal colors loaded: bg=$background, fg=$foreground" >> "$log"

        cat > "$HOME/.config/niri/colors.kdl" << EOF
        // Auto-generated from pywal — $(date)
        layout {
        focus-ring {
        active-gradient from="''${color5}" to="''${color4}" angle=45
        }
        border {
        active-gradient from="''${color5}" to="''${color4}" angle=45
        }
        }
        recent-windows {
        highlight {
        active-color "''${color4}"
        urgent-color "''${color5}"
        }
        }
        EOF

        niri msg action reload-config 2>/dev/null || true
        echo "Niri colors written and config reloaded" >> "$log"
      '';
    in
    {
      home.packages = with pkgs; [
        # Wayland utilities
        wl-clipboard
        cursor-clip
        swww
        udiskie
        xwayland-satellite
        playerctl
        brightnessctl
        pywal
        imagemagick
        niri-generate-colors
      ];

      home.file = {
        ".config/niri/config.kdl".source = ./config.kdl;
        ".config/niri/binds.kdl".source = ./binds.kdl;
        ".config/niri/outputs.kdl".source = ./outputs.kdl;
        ".config/niri/startup.kdl".source = ./startup.kdl;
      };
    };
}
