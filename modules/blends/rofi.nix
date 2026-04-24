{ ... }:
{
  flake.nixosModules.rofi =
    { pkgs, config, ... }:
    let
      username = config.my.username;
    in
    {

      # environment.systemPackages = with pkgs; [
      #   iwmenu
      #   bzmenu
      # ];

      persist.home.files = [ ".config/rofi/colors.rasi" ];
      colors.onReload = [ "rofi-generate-colors" ];

      home-manager.users.${username} =
        { ... }:
        let
          rofi-generate-colors = pkgs.writeShellScriptBin "rofi-generate-colors" ''
            set -euo pipefail
            log=/tmp/rofi-colors.log
            echo "Generating rofi colors at $(date)" >> "$log"

            if [ ! -f ~/.cache/wal/colors.sh ]; then
                echo "ERROR: ~/.cache/wal/colors.sh not found!" >> /tmp/rofi-colors.log
                exit 1
            fi

            set +u; source "$HOME/.cache/wal/colors.sh"; set -u
            cat > ~/.config/rofi/colors.rasi << EOF
            * {
                background:     ''${background}dd;
                background-alt: ''${color8}ff;
                foreground:     ''${foreground}ff;
                selected:       ''${color4}ff;
                active:         ''${color2}ff;
                urgent:         ''${color1}ff;
            }
            EOF
            echo "Rofi colors written and config reloaded" >> "$log"
          '';
        in
        {
          home.packages = [ rofi-generate-colors ];
          programs.rofi = {
            enable = true;
            # plugins = with pkgs; [ rofimoji rofi-calc rofi-games ];
          };
          xdg.configFile = {
            "rofi/config.rasi".text = ''
              configuration {
                  modi:                   "drun,filebrowser,window";
                  show-icons:             true;
                  display-drun:           "";
                  display-window:         " ";
                  display-filebrowser:    "";
                  display-window:         "";
                  drun-display-format:    "{name}";
                  window-format:          "{w} · {c} · {t}";
                  hover-select:           true;
                  me-select-entry:        "";
                  me-accept-entry:        "MousePrimary";
                  case-sensitive:         false;
              }
              @theme "theme.rasi"
            '';

            "rofi/theme.rasi".text = ''
                            @import "colors.rasi"

              * {
                  background-colour:           var(background);
                  foreground-colour:           var(foreground);
                  alternate-background:        var(background-alt);
                  selected-normal-background:  var(selected);
                  selected-normal-foreground:  var(foreground);
                  normal-foreground:           var(foreground);
                  urgent-background:           var(urgent);
                  urgent-foreground:           var(background);
                  active-background:           var(active);
                  active-foreground:           var(background);
              }

              window {
                  location:                    center;
                  anchor:                      center;
                  fullscreen:                  false;
                  width:                       1200px;
                  height:                      580px;
                  border-radius:               14px;
                  border:                      0px;
                  background-color:            @background-colour;
                  cursor:                      "default";
              }

              mainbox {
                  orientation:                 horizontal;
                  spacing:                     16px;
                  padding:                     16px;
                  background-color:            @background-colour;
                  children:                    [ "leftsidebar", "listview" ];
              }

              leftsidebar {
                  orientation:                 vertical;
                  spacing:                     8px;
                  padding:                     10px;
                  width:                       200px;
                  expand:                      false;
                  border-radius:               10px;
                  background-color:            @background-colour;
                  children:                    [ "inputbar", "mode-switcher" ];
              }

              inputbar {
                  padding:                     10px 14px;
                  border-radius:               8px;
                  border:                      0px;
                  expand:                      false;
                  background-color:            @alternate-background;
                  text-color:                  @foreground-colour;
                  children:                    [ "entry" ];
              }

              entry {
                  padding:                     0px;
                  background-color:            transparent;
                  text-color:                  @foreground-colour;
                  cursor:                      text;
                  placeholder:                 "Search";
                  placeholder-color:           @foreground-colour;
              }

              mode-switcher {
                  orientation:                 vertical;
                  spacing:                     6px;
                  expand:                      false;
                  background-color:            transparent;
              }

              button {
                  padding:                     10px 14px;
                  border-radius:               8px;
                  border:                      0px;
                  expand:                      false;
                  background-color:            @alternate-background;
                  text-color:                  @foreground-colour;
                  cursor:                      pointer;
                  horizontal-align:            0.0;
              }

              button selected {
                  background-color:            @selected-normal-background;
                  text-color:                  @selected-normal-foreground;
              }

              listview {
                  columns:                     6;
                  lines:                       20;
                  cycle:                       true;
                  dynamic:                     true;
                  scrollbar:                   false;
                  layout:                      vertical;
                  fixed-height:                false;
                  fixed-columns:               false;
                  expand:                      true;
                  spacing:                     0px;
                  background-color:            @background-colour;
                  cursor:                      "default";
              }

              element {
                  orientation:                 vertical;
                  spacing:                     8px;
                  padding:                     14px 8px;
                  border-radius:               8px;
                  border:                      0px;
                  background-color:            transparent;
                  text-color:                  @foreground-colour;
                  cursor:                      pointer;
              }

              element normal.normal {
                  background-color:            transparent;
                  text-color:                  var(normal-foreground);
              }

              element selected.normal {
                  background-color:            @alternate-background;
                  text-color:                  var(normal-foreground);
                  border:                      2px solid;
                  border-color:                @selected-normal-background;
                  border-radius:               8px;
              }

              element normal.urgent {
                  background-color:            var(urgent-background);
                  text-color:                  var(urgent-foreground);
              }

              element normal.active {
                  background-color:            var(active-background);
                  text-color:                  var(active-foreground);
              }

              element-icon {
                  size:                        64px;
                  background-color:            transparent;
                  horizontal-align:            0.5;
                  cursor:                      inherit;
              }

              element-text {
                  background-color:            transparent;
                  text-color:                  inherit;
                  horizontal-align:            0.5;
                  vertical-align:              0.5;
                  cursor:                      inherit;
              }
            '';
          };
        };
    };
}
