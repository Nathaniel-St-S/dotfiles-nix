_: {
  local.modules.niri = {
    system = {
      programs.niri.enable = true;
    };

    home =
      {
        config,
        lib,
        dlib,
        pkgs,
        ...
      }:
      let
        inherit (lib) mkOption types;
        inherit (dlib) kdl;

        cfg = config.my.niri;
        apps = config.my.defaults.apps;

        result = dlib.keys.render {
          backend = "niri";
          cmds = config.my.commands;
          binds = config.my.keys.binds;
        };

        niriBinds = lib.mapAttrs (
          key: action:
          let
            b = config.my.keys.binds.${key};
          in
          {
            inherit action;
            props =
              lib.optionalAttrs b.locked { allow-when-locked = true; }
              // lib.optionalAttrs (!b.repeat) { repeat = false; }
              // b.niriProps;
          }
        ) result.rendered;

        terminalRule = ''
          window-rule {
            ${kdl.matchAppId apps.terminal.appId}
            default-column-width { proportion 1.0; }
            background-effect {
              blur true
            }
          }
        '';

        popupRule = ''
          window-rule {
            ${kdl.matchAppId config.my.defaults.popupClass}
            open-floating true
            default-column-width { proportion 0.8; }
            default-window-height { proportion 0.8; }
            draw-border-with-background false
          }
        '';

        fullWidthRules =
          config.my.defaults.fullWidthApps
          |> lib.unique
          |> lib.concatMapStringsSep "\n" (id: ''
            window-rule {
              ${kdl.matchAppId id}
              default-column-width { proportion 1.0; }
            }
          '');

        rules = ''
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

          ${popupRule}
          ${terminalRule}
          ${fullWidthRules}

          window-rule {
            match app-id="dev.noctalia.Noctalia"
            open-floating true
            default-column-width { fixed 1080; }
            default-window-height { fixed 920; }
          }

          window-rule {
            match app-id="^dev\\.noctalia\\.luciole-chooser$"
            open-floating true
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
      in
      {
        options.my.niri = {

          outputs = mkOption {
            default = { };
            description = "Per-monitor settings keyed by niri output name (see `niri msg outputs`).";
            type = types.attrsOf (
              types.submodule {
                options = {
                  scale = mkOption {
                    type = types.nullOr types.number;
                    default = null;
                  };
                  mode = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    example = "2560x1440@144.000";
                  };
                  position = mkOption {
                    default = null;
                    type = types.nullOr (
                      types.submodule {
                        options = {
                          x = mkOption { type = types.int; };
                          y = mkOption { type = types.int; };
                        };
                      }
                    );
                  };
                  vrr = mkOption {
                    type = types.bool;
                    default = false;
                  };
                };
              }
            );
          };
        };

        config = {
          my.compositors = [ "niri" ];

          inherit (result) warnings;

          home.packages = with pkgs; [
            xwayland-satellite
          ];

          xdg.configFile = {
            "niri/binds.kdl".text = kdl.binds niriBinds;
            "niri/rules.kdl".text = rules;
            "niri/outputs.kdl".text = kdl.outputs cfg.outputs;

            "niri/startup.kdl".text = /* kdl */ ''
              spawn-at-startup "dbus-update-activation-environment" "--systemd" "WAYLAND_DISPLAY" "XDG_CURRENT_DESKTOP"
              hotkey-overlay {
                skip-at-startup
              }
            '';

            "niri/config.kdl".text = /* kdl */ ''
              include "startup.kdl"
              include "binds.kdl"
              include optional=true "noctalia.kdl"
              include optional=true "outputs.kdl"
              include optional=true "animations.kdl"
              include optional=true "rules.kdl"

              prefer-no-csd

              screenshot-path  "${config.my.screenshots.path}"
              gestures {
                hot-corners {
                  off
                }
              }

              cursor {
                xcursor-theme "${config.my.theme.cursor.name}"
                xcursor-size ${toString config.my.theme.cursor.size}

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
                  dwt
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
                          vec2 start = vec2(1.0, 1.0);
                          vec2 p = coords_geo.xy;
                          vec2 dir = vec2(-1.0, -1.0); // vector toward top-left
                          float dist = dot(p - start, dir);
                          float max_diag = 2.0;
                          float norm_dist = dist / max_diag;
                          if (norm_dist > prog) {
                              return vec4(0.0);
                          }
                          vec3 coords_tex = niri_geo_to_tex * coords_geo;
                          vec4 col = texture2D(niri_tex, coords_tex.xy);
                          return col;
                      }"
                  }
                  window-close {
                      duration-ms 1400
                      curve "ease-out-expo"
                      custom-shader r"
                      float ease_curve(float x) {
                          return x < 0.5 ? 4.0*x*x*x : 1.0 - pow(-2.0*x + 2.0, 3.0)/2.0;
                      }
                      vec4 close_color(vec3 coords_geo, vec3 size_geo) {
                          float t = niri_clamped_progress;
                          float prog = ease_curve(t);
                          int corner = 0; 
                          vec2 start;
                          if (corner == 0) start = vec2(0.0,0.0);
                          else if (corner == 1) start = vec2(1.0,0.0);
                          else if (corner == 2) start = vec2(0.0,1.0);
                          else start = vec2(1.0,1.0);
                          vec2 p = coords_geo.xy;
                          float dist = dot(p - start, vec2(1.0,1.0));
                          float max_diag = 2.0; // max of vec2(1,1)
                          float norm_dist = dist / max_diag;
                          if (norm_dist <= prog) {
                              return vec4(0.0);
                          }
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
  };
}
