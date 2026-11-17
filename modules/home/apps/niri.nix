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
      { inputs, pkgs, ... }:
      {
        home.packages = with pkgs; [
          xwayland-satellite
        ];

        services.udiskie = {
          enable = true;
          settings.program_options.file_manager = "nautilus";
        };

        xdg.configFile = {
          "niri/startup.kdl".text = /* kdl */ ''
            spawn-at-startup "dbus-update-activation-environment" "--systemd" "WAYLAND_DISPLAY" "XDG_CURRENT_DESKTOP"
            spawn-at-startup "valent" "--gapplication-service"
            spawn-at-startup "${pkgs.sunsetr}/bin/sunsetr"
            spawn-sh-at-startup "${pkgs.clipse}/bin/clipse -listen"
            hotkey-overlay {
              skip-at-startup
            }
          '';

          "niri/config.kdl".text = /* kdl */ ''
            include "startup.kdl"
            include "binds.kdl"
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

          "niri/rules.kdl".text = /* kdl */ ''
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

          "niri/outputs.kdl".text = /* kdl */ ''
            output "Dell Inc. DELL P2425H CHW6Q44" {
              scale 1
              position x=3456 y=0
            }

            output "eDP-1" {
              scale 1.25
              position x=1920 y=0
            }

            output "Dell Inc. DELL P2425HE HMVR004" {
              scale 1
              position x=0 y=0
            }
          '';

          "niri/binds.kdl".text = /* kdl */ ''
            binds {
              Mod+V              { spawn "noctalia" "msg" "panel-toggle" "clipboard"; }
              Mod+E              { spawn "${pkgs.nautilus}/bin/nautilus"; }
              Mod+Return         { spawn "${pkgs.ghostty}/bin/ghostty" "-e" "nu"; }
              Mod+Shift+Return   { spawn "${pkgs.ghostty}/bin/ghostty" "--class=popup.term" "-e" "nu"; }
              Mod+Space          { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
              Mod+S              { spawn "noctalia" "msg" "settings-toggle"; }
              Mod+P              { spawn "noctalia" "msg" "panel-toggle" "control-center"; }
              Mod+W              { spawn "noctalia" "msg" "panel-toggle" "wallpaper"; }
              Mod+B              { spawn "${
                inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta
              }/bin/zen-beta"; }
              Mod+Alt+X          { spawn "noctalia" "msg" "session" "lock"; }
              // Mod+Alt+X          { spawn "hyprlock"; }

              Mod+O repeat=false { toggle-overview; }

              Mod+Q repeat=false { close-window; }

              Mod+H              { focus-column-left; }
              Mod+J              { focus-window-or-workspace-down; }
              Mod+K              { focus-window-or-workspace-up; }
              Mod+L              { focus-column-right; }

              Mod+Shift+H        { move-column-left-or-to-monitor-left; }
              Mod+Shift+J        { move-window-down-or-to-workspace-down; }
              Mod+Shift+K        { move-window-up-or-to-workspace-up; }
              Mod+Shift+L        { move-column-right-or-to-monitor-right; }

              Mod+Ctrl+H         { focus-monitor-left; }
              Mod+Ctrl+J         { focus-monitor-down; }
              Mod+Ctrl+K         { focus-monitor-up; }
              Mod+Ctrl+L         { focus-monitor-right; }

              Mod+I              { focus-column-first; }
              Mod+A              { focus-column-last; }
              Mod+Shift+I        { move-column-to-first; }
              Mod+Shift+A        { move-column-to-last; }

              Mod+D              { focus-workspace-down; }
              Mod+U              { focus-workspace-up; }
              Mod+Shift+D        { move-column-to-workspace-down; }
              Mod+Shift+U        { move-column-to-workspace-up; }

              Mod+Ctrl+D         { move-workspace-down; }
              Mod+Ctrl+U         { move-workspace-up; }

              Mod+1              { focus-workspace 1; }
              Mod+2              { focus-workspace 2; }
              Mod+3              { focus-workspace 3; }
              Mod+4              { focus-workspace 4; }
              Mod+5              { focus-workspace 5; }
              Mod+6              { focus-workspace 6; }
              Mod+7              { focus-workspace 7; }
              Mod+8              { focus-workspace 8; }
              Mod+9              { focus-workspace 9; }
              Mod+Ctrl+1         { move-column-to-workspace 1; }
              Mod+Ctrl+2         { move-column-to-workspace 2; }
              Mod+Ctrl+3         { move-column-to-workspace 3; }
              Mod+Ctrl+4         { move-column-to-workspace 4; }
              Mod+Ctrl+5         { move-column-to-workspace 5; }
              Mod+Ctrl+6         { move-column-to-workspace 6; }
              Mod+Ctrl+7         { move-column-to-workspace 7; }
              Mod+Ctrl+8         { move-column-to-workspace 8; }
              Mod+Ctrl+9         { move-column-to-workspace 9; }

              Mod+Tab            { focus-workspace-previous; }

              Mod+BracketLeft    { consume-or-expel-window-left; }
              Mod+BracketRight   { consume-or-expel-window-right; }

              Mod+Comma          { consume-window-into-column; }
              Mod+Period         { expel-window-from-column; }

              Mod+R              { switch-preset-column-width; }
              Mod+Alt+R          { switch-preset-column-width-back; }
              Mod+Shift+R        { switch-preset-window-height; }
              Mod+Ctrl+R         { reset-window-height; }
              Mod+M              { maximize-column; }
              f11                { fullscreen-window; }

              Mod+F              { expand-column-to-available-width; }

              Mod+C              { center-column; }

              Mod+Ctrl+C         { center-visible-columns; }

              Mod+Minus          { set-column-width "-10%"; }
              Mod+Equal          { set-column-width "+10%"; }

              Mod+Shift+Minus    { set-window-height "-10%"; }
              Mod+Shift+Equal    { set-window-height "+10%"; }

              Mod+Shift+F        { toggle-window-floating; }
              Mod+Alt+F          { switch-focus-between-floating-and-tiling; }

              Mod+Alt+B          { toggle-column-tabbed-display; }

              Print              { screenshot; }
              Ctrl+Print         { screenshot-screen; }
              Alt+Print          { screenshot-window; }
              Mod+Shift+C        { set-dynamic-cast-window; }
              Mod+Alt+C          { set-dynamic-cast-monitor; }
              Mod+Shift+E        { clear-dynamic-cast-target; }

              Mod+Shift+X        { quit; }

              Mod+Shift+P        { power-off-monitors; }

              Mod+Escape allow-inhibiting=false { toggle-keyboard-shortcuts-inhibit; }

              XF86AudioRaiseVolume allow-when-locked=true  { spawn "${pkgs.wireplumber}/bin/wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.05+"; }
              XF86AudioLowerVolume allow-when-locked=true  { spawn "${pkgs.wireplumber}/bin/wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.05-"; }
              XF86AudioMute        allow-when-locked=true  { spawn "${pkgs.wireplumber}/bin/wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }
              XF86AudioMicMute     allow-when-locked=true  { spawn "${pkgs.wireplumber}/bin/wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle"; }

              XF86MonBrightnessUp allow-when-locked=true   { spawn "${pkgs.brightnessctl}/bin/brightnessctl" "--class=backlight" "set" "+5%"; }
              XF86MonBrightnessDown allow-when-locked=true { spawn "${pkgs.brightnessctl}/bin/brightnessctl" "--class=backlight" "set" "5%-"; }

              Mod+TouchpadScrollDown allow-when-locked=true { spawn "${pkgs.wireplumber}/bin/wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.02+"; }
              Mod+TouchpadScrollUp allow-when-locked=true { spawn "${pkgs.wireplumber}/bin/wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.02-"; }

              XF86AudioPlay allow-when-locked=true { spawn "${pkgs.playerctl}/bin/playerctl" "play-pause"; }
              XF86AudioNext allow-when-locked=true { spawn "${pkgs.playerctl}/bin/playerctl" "next"; }
              XF86AudioPrev allow-when-locked=true { spawn "${pkgs.playerctl}/bin/playerctl" "previous"; }

              Mod+Alt+J allow-when-locked=true { spawn "${pkgs.playerctl}/bin/playerctl" "previous"; }
              Mod+Alt+K allow-when-locked=true { spawn "${pkgs.playerctl}/bin/playerctl" "play-pause"; }
              Mod+Alt+L allow-when-locked=true { spawn "${pkgs.playerctl}/bin/playerctl" "next"; }
            }
          '';

          "niri/animations.kdl".text = /* kdl */ ''
            animations {
                workspace-switch {
                    spring damping-ratio=0.80 stiffness=523 epsilon=0.0001
                }
                window-open {
                    duration-ms 1400
                    curve "ease-out-expo"
                    custom-shader r"
                    float ease_curve(float x) {
                        return x < 0.5 ? 4.0*x*x*x : 1.0 - pow(-2.0*x + 2.0, 3.0)/2.0;
                    }

                    vec4 open_color(vec3 coords_geo, vec3 size_geo) {
                        float t = niri_clamped_progress;
                        float prog = ease_curve(t);

                        // bottom-right corner
                        vec2 start = vec2(1.0, 1.0);

                        // compute distance along diagonal from corner
                        vec2 p = coords_geo.xy;
                        vec2 dir = vec2(-1.0, -1.0); // vector toward top-left
                        float dist = dot(p - start, dir);

                        // normalize distance to max diagonal (from corner to opposite)
                        float max_diag = 2.0;
                        float norm_dist = dist / max_diag;

                        // pixels not yet reached by sweep are invisible
                        if (norm_dist > prog) {
                            return vec4(0.0);
                        }

                        // sample normally
                        vec3 coords_tex = niri_geo_to_tex * coords_geo;
                        vec4 col = texture2D(niri_tex, coords_tex.xy);

                        return col;
                    }"
                }

                
                window-close {
                    duration-ms 1400
                    curve "ease-out-expo"
                    custom-shader r"
                    // ease-in-out cubic curve helper
                    float ease_curve(float x) {
                        return x < 0.5 ? 4.0*x*x*x : 1.0 - pow(-2.0*x + 2.0, 3.0)/2.0;
                    }

                    vec4 close_color(vec3 coords_geo, vec3 size_geo) {
                        float t = niri_clamped_progress;


                        float prog = ease_curve(t);

                        // choose corner: 0=top-left,1=top-right,2=bottom-left,3=bottom-right

                        int corner = 0; 
                        vec2 start;
                        if (corner == 0) start = vec2(0.0,0.0);
                        else if (corner == 1) start = vec2(1.0,0.0);
                        else if (corner == 2) start = vec2(0.0,1.0);
                        else start = vec2(1.0,1.0);


                        // compute distance along diagonal from corner

                        vec2 p = coords_geo.xy;
                        float dist = dot(p - start, vec2(1.0,1.0));

                        // normalize distance to max diagonal
                        float max_diag = 2.0; // max of vec2(1,1)
                        float norm_dist = dist / max_diag;


                        // If pixel is behind the sweeping line, make it invisible

                        if (norm_dist <= prog) {
                            return vec4(0.0);
                        }

                        // sample normally
                        vec3 coords_tex = niri_geo_to_tex * coords_geo;
                        vec4 col = texture2D(niri_tex, coords_tex.xy);

                        return col;
                    }"
                }

                
                horizontal-view-movement {
                    spring damping-ratio=0.85 stiffness=423 epsilon=0.0001
                }
                window-movement {
                    spring damping-ratio=0.75 stiffness=323 epsilon=0.0001
                }
                window-resize {
                    custom-shader r"
                        vec4 resize_color(vec3 coords_curr_geo, vec3 size_curr_geo) {
                            vec3 coords_tex_next = niri_geo_to_tex_next * coords_curr_geo;
                            vec4 color = texture2D(niri_tex_next, coords_tex_next.st);
                            return color;
                        }
                    "
                }
                config-notification-open-close {
                    spring damping-ratio=0.65 stiffness=923 epsilon=0.001
                }
                screenshot-ui-open {
                    duration-ms 200
                    curve "ease-out-quad"
                }
                overview-open-close {
                    spring damping-ratio=0.85 stiffness=800 epsilon=0.0001
                }
            }
          '';
        };
      };
  };
}
