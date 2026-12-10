{ inputs, ... }:
{
  local.modules.umbriel = {
    system = {
      imports = [ inputs.umbriel.nixosModules.default ];
      programs.umbriel.enable = true;
    };

    home =
      {
        config,
        lib,
        dlib,
        ...
      }:
      let
        inherit (lib) mkOption types;
        cfg = config.my.umbriel;
        apps = config.my.defaults.apps;
        cursor = config.my.theme.cursor;

        result = dlib.keys.render {
          backend = "umbriel";
          cmds = config.my.commands;
          binds = config.my.keys.binds;
        };

        umbrielBinds =
          result.rendered
          |> lib.mapAttrs (
            key: action:
            let
              b = config.my.keys.binds.${key};
              extra =
                lib.optionalAttrs b.locked { allow_when_locked = true; }
                // lib.optionalAttrs (!b.repeat) { repeat = false; }
                // b.umbrielProps;
            in
            if extra == { } then action else { inherit action; } // extra
          );

        fullWidthApps = lib.unique config.my.defaults.fullWidthApps;

        fullWidthPattern =
          fullWidthApps
          |> map lib.escapeRegex
          |> lib.concatStringsSep "|"
          |> (p: "^(${p})$");

        bundledEffect =
          kind: name: "${config.programs.umbriel.package}/share/umbriel/effects/${kind}/${name}/effect.toml";
      in
      {
        imports = [ inputs.umbriel.homeModules.default ];

        options.my.umbriel = {
          outputs = mkOption {
            type = types.attrsOf types.attrs;
            default = { };
            description = "Per-monitor settings passed to programs.umbriel.settings.output.";
          };
        };

        config = {
          my.compositors = [ "umbriel" ];

          inherit (result) warnings;

          programs.umbriel = {
            enable = true;
            settings = {
              include = {
                files = [
                  (bundledEffect "border" "pulse")
                  (bundledEffect "animation" "reveal")
                  (bundledEffect "animation" "squash")
                  (bundledEffect "cursor" "trail")
                ];
                optional.files = lib.optional (
                  config.my.defaults.desktopShell == "noctalia"
                ) "${config.xdg.configHome}/umbriel/noctalia.toml";
              };

              general = {
                autostart = lib.optional (config.my.defaults.desktopShell == "noctalia") "noctalia";
                xwayland = true;
                show_cheatsheet = false;
                focus_on_activate = true;
              };

              overview = {
                workspace_wallpaper = false;
                background_blur = false;
                shortcuts = false;
                titles = false;
                close_buttons = false;
              };

              animation.scratchpad.dim = 0.2;

              colors = {
                shadow = "#00000077";
                overview = {
                  workspace_background = "#00000000";
                  background_tint = "#00000000";
                };
              };

              layout = {
                mode = "scrolling";
                gap = 2;
                extent_presets = [
                  0.25
                  0.5
                  0.75
                  1.0
                ];
                scrolling.center_focused = "never";
                tabs = {
                  default_display = "normal";
                  new_tab_position = "after_active";
                  wrap_focus = true;
                  scroll_switches_tabs = true;
                  middle_click_closes = true;
                };
              };

              appearance = {
                prefer_no_csd = true;
                border_width = 2;
                corner_radius = 4;
                shadow = {
                  softness = 30;
                  offset_x = 0;
                  offset_y = 5;
                };
                tab_bar = {
                  style = "titles"; # | indicator
                  position = "top"; # | left
                  height = 24; # | 6
                  hide_when_single = false;
                };
              };

              input = {
                keyboard = {
                  repeat_rate = 150;
                  repeat_delay = 400;
                  numlock_toggle = true;
                };
                touchpad = {
                  tap = true;
                  natural_scroll = true;
                  disable_while_typing = true;
                };
                cursor = {
                  theme = cursor.name;
                  size = cursor.size;
                  follows_focus = true;
                  hide_when_typing = true;
                  hide_timeout_ms = 1000;
                };
                focus = {
                  follows_mouse = "sloppy";
                  follows_mouse_max_scroll = 0.0;
                };
              };

              output = cfg.outputs;

              window_rule = [
                {
                  match.app_id = "^${lib.escapeRegex config.my.defaults.popupClass}$";
                  default_floating = true;
                  default_floating_size = {
                    width = 0.8;
                    height = 0.8;
                  };
                }
                {
                  match.app_id = "^${lib.escapeRegex apps.terminal.appId}$";
                  default_scrolling_extent = 1.0;
                  blur = true;
                }
                {
                  match.app_id = "^dev\\.noctalia\\.Noctalia$";
                  default_floating = true;
                  default_floating_size_px = {
                    width = 1080;
                    height = 920;
                  };
                }
                {
                  match.app_id = "^dev\\.noctalia\\.luciole-chooser$";
                  default_floating = true;
                }
              ]
              ++ lib.optional (fullWidthApps != [ ]) {
                match.app_id = fullWidthPattern;
                default_scrolling_extent = 1.0;
              };

              layer_rule = [
                {
                  match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
                  blur = true;
                  blur_ignore_alpha = 0.5;
                  blur_popups = true;
                }
              ];

              keybinds = umbrielBinds;
            };
          };
        };
      };
  };
}
