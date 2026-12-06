_: {
  local.modules.mango = {
    system =
      { pkgs, ... }:
      {
        programs.mango = {
          enable = true;
          package = pkgs.mango;
        };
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
        cfg = config.my.mango;
        apps = config.my.defaults.apps;

        result = dlib.keys.render {
          backend = "mango";
          cmds = config.my.commands;
          binds = config.my.keys.binds;
        };

        bindLines =
          result.rendered
          |> lib.mapAttrsToList (
            key: action:
            let
              b = config.my.keys.binds.${key};
              flags = (lib.optionalString b.locked "l") + (lib.optionalString (!b.repeat) "n");
            in
            "bind${flags}=${dlib.keys.mangoKey key},${action}"
          )
          |> lib.concatStringsSep "\n";

        fullWidthPattern =
          ([ apps.terminal.appId ] ++ config.my.defaults.fullWidthApps)
          |> lib.unique
          |> map lib.escapeRegex
          |> lib.concatStringsSep "|"
          |> (p: "^(${p})$");

        renderMonitorRule =
          name: o:
          let
            parts =
              lib.optional (o.make == null && o.model == null) "name:^${lib.escapeRegex name}$"
              ++ lib.optional (o.make != null) "make:${o.make}"
              ++ lib.optional (o.model != null) "model:${o.model}"
              ++ lib.optional (o.width != null) "width:${toString o.width}"
              ++ lib.optional (o.height != null) "height:${toString o.height}"
              ++ lib.optional (o.refresh != null) "refresh:${toString o.refresh}"
              ++ lib.optional (o.x != null) "x:${toString o.x}"
              ++ lib.optional (o.y != null) "y:${toString o.y}"
              ++ lib.optional (o.scale != null) "scale:${toString o.scale}"
              ++ lib.optional (o.vrr != null) "vrr:${if o.vrr then "1" else "0"}"
              ++ lib.optional (o.primary != null) "primary:${if o.primary then "1" else "0"}";
          in
          "monitor_rule=${lib.concatStringsSep "," parts}";

        monitorRules = cfg.outputs |> lib.mapAttrsToList renderMonitorRule |> lib.concatStringsSep "\n";
      in
      {
        options.my.mango.outputs = mkOption {
          default = { };
          description = "Per-monitor Mango rules keyed by connector name (e.g. eDP-1).";
          type = types.attrsOf (
            types.submodule {
              options = {
                make = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                };
                model = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                };
                width = mkOption {
                  type = types.nullOr types.int;
                  default = null;
                };
                height = mkOption {
                  type = types.nullOr types.int;
                  default = null;
                };
                refresh = mkOption {
                  type = types.nullOr types.number;
                  default = null;
                };
                x = mkOption {
                  type = types.nullOr types.int;
                  default = null;
                };
                y = mkOption {
                  type = types.nullOr types.int;
                  default = null;
                };
                scale = mkOption {
                  type = types.nullOr types.number;
                  default = null;
                };
                vrr = mkOption {
                  type = types.nullOr types.bool;
                  default = null;
                };
                primary = mkOption {
                  type = types.nullOr types.bool;
                  default = null;
                };
              };
            }
          );
        };

        config = {
          my.compositors = [ "mango" ];

          inherit (result) warnings;

          xdg.configFile = {
            "mango/config.conf".text = ''
              ${lib.optionalString (config.my.defaults.desktopShell == "noctalia") "exec_once=noctalia"}

              ${monitorRules}

              border_px=2
              no_border_when_single=0
              border_radius=4
              no_radius_when_single=0
              gap_inner_horizontal=2
              gap_inner_vertical=2
              gap_outer_horizontal=2
              gap_outer_vertical=2

              shadows=1
              shadow_only_floating=0
              layer_shadows=0
              shadows_size=10
              shadows_blur=15
              shadows_position_x=0
              shadows_position_y=5
              shadows_color=0x00000077
              blur=1
              blur_layer=0
              blur_optimized=1

              circle_layout=scroller,tile,dwindle,monocle
              scroller_structs=0
              scroller_default_proportion=0.5
              scroller_default_proportion_single=1.0
              scroller_ignore_proportion_single=0
              scroller_proportion_preset=0.25,0.5,0.75,1.0
              scroller_focus_center=0
              scroller_prefer_center=0
              scroller_prefer_overspread=0
              edge_scroller_pointer_focus=1
              tag_rule=id:*,layout_name:scroller

              scratchpad_width_ratio=0.8
              scratchpad_height_ratio=0.8
              scratchpad_cross_monitor=1

              sloppy_focus=1
              warp_cursor=1
              focus_on_activate=1
              view_current_to_back=1
              cursor_theme=${config.my.theme.cursor.name}
              cursor_size=${toString config.my.theme.cursor.size}
              cursor_hide_timeout=1
              repeat_rate=150
              repeat_delay=400
              numlock_on=1
              device_rule=type:trackpad,tap_to_click:1,natural_scrolling:1

              window_rule=scroller_proportion:1.0,app_id:${fullWidthPattern}
              window_rule=is_floating:1,width:1080,height:920,app_id:^dev\.noctalia\.Noctalia$
              window_rule=is_floating:1,app_id:^dev\.noctalia\.luciole-chooser$

              source=~/.config/mango/binds.conf
              ${lib.optionalString (
                config.my.defaults.desktopShell == "noctalia"
              ) "source_optional=~/.config/mango/noctalia.conf"}
            '';

            "mango/binds.conf".text = bindLines;
          };
        };
      };
  };
}
