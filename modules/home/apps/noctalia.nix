{ inputs, ... }:
{
  local.modules.noctalia.home =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      apps = config.my.defaults.apps;

      compositorThemes = {
        niri = {
          id = "niri";
          file = ".config/niri/noctalia.kdl";
        };
        umbriel = {
          id = "umbriel";
          dir = ".config/umbriel";
        };
        mango = {
          id = "mango";
          file = ".config/mango/noctalia.conf";
        };
      };

      activeCompositorThemes =
        config.my.compositors |> lib.filter (c: compositorThemes ? ${c}) |> map (c: compositorThemes.${c});
    in
    {
      imports = [
        inputs.noctalia.homeModules.default
        inputs.wallpapers.homeManagerModules.default
      ];

      home.packages = with pkgs; [ brightnessctl ];

      programs.noctalia = {
        enable = true;
        package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
          git = pkgs.gitMinimal;
        };
        systemd.enable = true;

        settings = {
          shell = {
            launch_apps_as_systemd_services = true;
            avatar_path = "${../../../pics/nathaniels-profile.jpg}";
            niri_overview_type_to_launch_enabled = true;
            show_close_buttons = false;
            screen_time_enabled = true;
            polkit_agent = true;

            session = {
              show_shortcuts = false;
              actions = [
                {
                  action = "lock";
                  variant = "primary";
                }
                {
                  action = "logout";
                  variant = "ghost";
                }
                {
                  action = "suspend";
                  variant = "ghost";
                }
                {
                  action = "reboot";
                  variant = "secondary";
                }
                {
                  action = "shutdown";
                  variant = "destructive";
                }
              ];
            };

            panel = {
              session_placement = "attached";
              open_near_click_session = true;
              launcher_placement = "attached";
            };

            launcher = {
              categories = false;
              app_grid = true;
            };

            screen_corners = {
              enabled = true;
              size = 24;
            };

            screenshot = {
              save_to_file = true;
              directory = config.my.screenshots.directory;
              filename_pattern = config.my.screenshots.filenamePattern;
              format = config.my.screenshots.format;
              copy_to_clipboard = config.my.screenshots.copyToClipboard;
              append_mode_suffix = false;

              freeze_screen = true;
              confirm_region = true;
              remember_last_region = true;
              region_modifier = "none";
              show_cursor = false;
              region_border_width = 2.0;
              region_dim_opacity = 0.65;
              show_region_hint = true;
              show_region_dimensions = true;

              annotate = true;
              skip_annotate_on_copy_save = false;
            };

            greeter_sync = {
              auto_sync = true;
              privilege_command = builtins.concatStringsSep " " (
                config.my.defaults.apps.terminal.run [ "pkexec" ]
              );
            };
          };

          # hot_corners = {
          #   enabled = true;
          #   delay_ms = 200;
          #   top_left = {
          #     action = "window_switcher";
          #   };
          #   top_right = {
          #     action = "control_center";
          #   };
          # };

          nightlight = {
            enabled = true;
            temperature_day = 6500;
            temperature_night = 4000;
          };

          location = {
            auto_locate = true;
            # custom_schedule = true;
            # sunset = "20:30";
            # sunrise = "06:30";
          };

          weather = {
            enabled = true;
            unit = "metric";
          };

          battery = {
            warning_threshold = 20;
          };

          wallpaper = {
            enabled = true;
            fill_mode = "crop"; # center | crop | fit | stretch | repeat | span
            directory = "${config.xdg.dataHome}/wallpapers";
            default.path = "${config.xdg.dataHome}/wallpapers/flowers/pink_flowers.jpg";
            per_monitor_directories = false;
          };

          theme = {
            mode = "dark";
            source = "wallpaper";
            wallpaper_scheme = "m3-tonal-spot";
            templates = {
              enable_builtin_templates = true;
              builtin_ids =
                (map (c: c.id) activeCompositorThemes)
                ++ lib.optional (apps.terminal.noctaliaTemplate != null) apps.terminal.noctaliaTemplate
                ++ lib.optional (apps.fileManager.noctaliaTemplate != null) apps.fileManager.noctaliaTemplate;
              enable_community_templates = true;
              community_ids = [
                "neovim"
                "zen-browser"
              ];
              user = {
                ls_colors = {
                  input_path = "$XDG_CONFIG_HOME/noctalia/templates/ls-colors.template";
                  output_path = "$XDG_CACHE_HOME/noctalia/ls_colors";
                };
                terminal-sequences = {
                  input_path = "$XDG_CONFIG_HOME/noctalia/templates/terminal-sequences.template";
                  output_path = "$XDG_CACHE_HOME/terminal-sequences";
                  post_hook = "tee /dev/pts/[0-9]* < $XDG_CACHE_HOME/terminal-sequences";
                };
              };
            };
          };

          plugins = {
            enabled = [
              # "noctalia/bongocat"
              "dotnetrob/cat"
            ];
            auto_update = "official";
          };

          dock = {
            enabled = true;
            position = "left";
            active_monitor_only = true;
            auto_hide = true;
            smart_auto_hide = false;
            reserve_space = false;
            launcher_position = "start";
            launcher_icon = "flower";
            icon_size = 36;
            main_axis_padding = 12;
            item_spacing = 4;
          };

          bar = {
            default = {
              position = "top";
              auto_hide = false;
              smart_auto_hide = true;
              reserve_space = false;
              show_on_workspace_switch = false;
              margin_ends = 10;
              margin_edge = 5;
              start = [
                "nightlight"
                "audio_visualizer"
              ];
              center = [
                "clock"
              ];
              end = [
                "media"
                "spacer"
                "notifications"
              ];
            };

            accessory = {
              position = "bottom";
              auto_hide = false;
              smart_auto_hide = true;
              reserve_space = false;
              show_on_workspace_switch = false;
              margin_ends = 100;
              start = [
                "power_profile"
                "caffeine"
                "spacer"
                "dotnetrob/cat:cat"
              ];
              center = [
                "workspaces"
              ];
              end = [
                "network"
                "volume"
                "bluetooth"
                "brightness"
                "battery"
                "privacy"
                "session"
              ];
            };

            # side = {
            #   position = "right";
            #   auto_hide = false;
            #   reserve_space = false;
            #   show_on_workspace_switch = false;
            #   margin_ends = 425;
            #   padding = 0;
            #   thickness = 24;
            #   scale = 0.85;
            #   font_scale = 0.85;
            #   start = [
            #   ];
            #   center = [
            #     "noctalia/bongocat:cat"
            #     "workspaces"
            #   ];
            #   end = [
            #   ];
            # };
          };

          widget = {
            brightness = {
              show_label = true;
            };

            volume = {
              show_label = true;
            };

            network = {
              show_label = false;
            };

            # "noctalia/bongocat:cat" = {
            #   input_devices = [
            #     "/dev/input/by-id/usb-Sino_Wealth_DIERYA_DK68SE-event-kbd"
            #     "/dev/input/by-id/keyd-virtual-kbd"
            #   ];
            #   audio_spectrum = true;
            #   tappy_mode = true;
            #   use_mpris_filter = true;
            # };

            "dotnetrob/cat:cat" = {
              poll_interval = 5;
              walk_threshold = 10;
              run_threshold = 50;
            };

            workspaces = {
              show_labels = false;
              hide_when_empty = true;
              pill_scale = 0.90;
              active_pill_size = 2.00;
            };

            clock = {
              format = "{:%b %d - %H:%M}";
            };

            media = {
              hide_when_no_media = true;
              title_scroll = "on_hover";
            };

            audio_visualizer = {
              width = 92;
              bands = 48;
              mirrored = true;
              centered = true;
            };

            battery = {
              display_mode = "graphic";
            };

            "control-center" = {
              custom_image = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg";
            };
          };

          idle.behavior = {
            dim = {
              enabled = true;
              timeout = 270;
              command = "brightnessctl -s set 10";
              resume_command = "brightnessctl -r";
            };

            "kbd-backlight-off" = {
              enabled = true;
              timeout = 480;
              command = "brightnessctl -sd rgb:kbd_backlight set 0";
              resume_command = "brightnessctl -rd rgb:kbd_backlight";
            };

            "screen-off" = {
              enabled = true;
              timeout = 480;
              command = "noctalia msg dpms-off";
              resume_command = "noctalia msg dpms-on";
            };

            lock = {
              enabled = true;
              timeout = 300;
              command = "noctalia msg session lock";
            };

            suspend = {
              enabled = true;
              timeout = 600;
              command = "systemctl suspend";
            };
          };

          lockscreen = {
            enabled = true;
          };
        };
      };

      xdg.configFile."noctalia/templates/ls-colors.template".text = ''
        di=01;38;2;{{ colors.terminal_normal_blue.default.red }};{{ colors.terminal_normal_blue.default.green }};{{ colors.terminal_normal_blue.default.blue }}:fi=00;38;2;{{ colors.terminal_foreground.default.red }};{{ colors.terminal_foreground.default.green }};{{ colors.terminal_foreground.default.blue }}:ln=01;38;2;{{ colors.terminal_normal_cyan.default.red }};{{ colors.terminal_normal_cyan.default.green }};{{ colors.terminal_normal_cyan.default.blue }}:pi=40;38;2;{{ colors.terminal_normal_yellow.default.red }};{{ colors.terminal_normal_yellow.default.green }};{{ colors.terminal_normal_yellow.default.blue }}:so=01;38;2;{{ colors.terminal_normal_magenta.default.red }};{{ colors.terminal_normal_magenta.default.green }};{{ colors.terminal_normal_magenta.default.blue }}:bd=40;01;38;2;{{ colors.terminal_normal_yellow.default.red }};{{ colors.terminal_normal_yellow.default.green }};{{ colors.terminal_normal_yellow.default.blue }}:cd=40;01;38;2;{{ colors.terminal_normal_yellow.default.red }};{{ colors.terminal_normal_yellow.default.green }};{{ colors.terminal_normal_yellow.default.blue }}:or=40;01;38;2;{{ colors.terminal_normal_red.default.red }};{{ colors.terminal_normal_red.default.green }};{{ colors.terminal_normal_red.default.blue }}:mi=00:ex=01;38;2;{{ colors.terminal_normal_green.default.red }};{{ colors.terminal_normal_green.default.green }};{{ colors.terminal_normal_green.default.blue }}
      '';

      xdg.configFile."noctalia/templates/terminal-sequences.template".source =
        pkgs.runCommand "terminal-sequences.template" { }
          ''
            printf '\033]10;{{ colors.terminal_foreground.default.hex }}\007'   > $out
            printf '\033]11;{{ colors.terminal_background.default.hex }}\007'  >> $out
            printf '\033]4;0;{{ colors.terminal_normal_black.default.hex }}\007'    >> $out
            printf '\033]4;1;{{ colors.terminal_normal_red.default.hex }}\007'     >> $out
            printf '\033]4;2;{{ colors.terminal_normal_green.default.hex }}\007'   >> $out
            printf '\033]4;3;{{ colors.terminal_normal_yellow.default.hex }}\007'  >> $out
            printf '\033]4;4;{{ colors.terminal_normal_blue.default.hex }}\007'    >> $out
            printf '\033]4;5;{{ colors.terminal_normal_magenta.default.hex }}\007' >> $out
            printf '\033]4;6;{{ colors.terminal_normal_cyan.default.hex }}\007'    >> $out
            printf '\033]4;7;{{ colors.terminal_normal_white.default.hex }}\007'   >> $out
            printf '\033]4;8;{{ colors.terminal_bright_black.default.hex }}\007'   >> $out
            printf '\033]4;9;{{ colors.terminal_bright_red.default.hex }}\007'     >> $out
            printf '\033]4;10;{{ colors.terminal_bright_green.default.hex }}\007'  >> $out
            printf '\033]4;11;{{ colors.terminal_bright_yellow.default.hex }}\007' >> $out
            printf '\033]4;12;{{ colors.terminal_bright_blue.default.hex }}\007'   >> $out
            printf '\033]4;13;{{ colors.terminal_bright_magenta.default.hex }}\007' >> $out
            printf '\033]4;14;{{ colors.terminal_bright_cyan.default.hex }}\007'   >> $out
            printf '\033]4;15;{{ colors.terminal_bright_white.default.hex }}\007'  >> $out
            printf '\033]19;{{ colors.terminal_selection_fg.default.hex }}\007'    >> $out
            printf '\033]17;{{ colors.terminal_selection_bg.default.hex }}\007'    >> $out
            printf '\033]12;{{ colors.terminal_cursor.default.hex }}\007'          >> $out
          '';
      my.persistence = {
        files = [
          ".config/nvim/lua/matugen.lua"
        ]
        ++ (activeCompositorThemes |> lib.filter (c: c ? file) |> map (c: c.file))
        ++ lib.optional (apps.terminal.noctaliaThemeFile != null) apps.terminal.noctaliaThemeFile
        ++ lib.optional (apps.fileManager.noctaliaThemeFile != null) apps.fileManager.noctaliaThemeFile;
        directories = [
          ".local/state/noctalia"
          ".config/noctalia"
          ".cache/noctalia"
        ]
        ++ (activeCompositorThemes |> lib.filter (c: c ? dir) |> map (c: c.dir));
      };
    };
}
