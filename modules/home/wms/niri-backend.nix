_: {
  local.modules.niri.home =
    {
      config,
      lib,
      dlib,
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

        xdg.configFile = {
          "niri/binds.kdl".text = kdl.binds niriBinds;
          "niri/rules.kdl".text = rules;
          "niri/outputs.kdl".text = kdl.outputs cfg.outputs;
        };
      };
    };
}
