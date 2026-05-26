_: {
  flake.nixosModules.niri =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      programs.niri.enable = true;
      services.udisks2.enable = true;

      home-manager.users.${username} =
        { pkgs, ... }:
        let
          niri-generate-colors = pkgs.writeShellScriptBin "niri-generate-colors" ''
            set -euo pipefail
            log=/tmp/niri-colors.log
            echo "Generating niri colors at $(date)" >> "$log"
            if [ ! -f "$HOME/.cache/wal/colors.sh" ]; then
              echo "ERROR: ~/.cache/wal/colors.sh not found!" >> "$log"; exit 1
            fi
            set +u; source "$HOME/.cache/wal/colors.sh"; set -u
            cat > "$HOME/.config/niri/colors.kdl" << EOF
            // Auto-generated from pywal — $(date)
            layout {
              focus-ring {
                active-gradient from="''${color5}" to="''${color4}" angle=45;
              }
              border {
                active-gradient from="''${color5}" to="''${color4}" angle=45;
              }
            }
            recent-windows {
              highlight {
                active-color "''${color4}";
                urgent-color "''${color5}";
              }
            }
            EOF
            niri msg action reload-config 2>/dev/null || true
            echo "Niri colors written and config reloaded" >> "$log"
          '';
        in
        {
          home.packages = with pkgs; [
            wl-clipboard
            clipse
            awww
            udiskie
            xwayland-satellite
            playerctl
            brightnessctl
            pywal
            imagemagick
            niri-generate-colors
          ];
          colors.onReload = [ "niri-generate-colors" ];

          services.udiskie.enable = true;

          home = {
            persistence."/persist".files = [ ".config/niri/colors.kdl" ];

            file = {
              ".config/niri/config.kdl".source = ./config.kdl;
              ".config/niri/binds.kdl".source = ./binds.kdl;
              ".config/niri/outputs.kdl".source = ./outputs.kdl;
              ".config/niri/startup.kdl".source = ./startup.kdl;
              ".config/niri/animations.kdl".source = ./animations.kdl;
              ".config/niri/rules.kdl".source = ./rules.kdl;
            };
          };
        };
    };
}
