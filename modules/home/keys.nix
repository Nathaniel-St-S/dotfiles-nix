_: {
  local.modules.keys.home =
    {
      lib,
      dlib,
      ...
    }:
    let
      inherit (lib) mkOption mkDefault types;
      inherit (dlib.keys) act knownCompositors;

      bindType =
        types.coercedTo (types.addCheck types.attrs (a: a ? kind)) (action: { inherit action; })
          (
            types.submodule {
              options = {
                action = mkOption {
                  type = types.raw;
                  description = "A value from dlib.keys.act.";
                };
                locked = mkOption {
                  type = types.bool;
                  default = false;
                  description = "Also works while the screen is locked.";
                };
                repeat = mkOption {
                  type = types.bool;
                  default = true;
                  description = "Fire again while the key is held.";
                };
                compositors = mkOption {
                  type = types.either (types.enum [ "all" ]) (types.listOf (types.enum knownCompositors));
                  default = "all";
                  description = "Target compositors: \"all\" or a list of compositor names.";
                };
                niriProps = mkOption {
                  type = types.attrsOf (
                    types.oneOf [
                      types.bool
                      types.int
                      types.str
                    ]
                  );
                  default = { };
                  description = "Extra niri-only bind properties, e.g. { allow-inhibiting = false; }.";
                };
                umbrielProps = mkOption {
                  type = types.attrsOf (
                    types.oneOf [
                      types.bool
                      types.int
                      types.str
                    ]
                  );
                  default = { };
                  description = "Extra umbriel-only bind properties, e.g. { allow_when_inhibited = true; }.";
                };
              };
            }
          );

      locked = action: {
        inherit action;
        locked = true;
      };
      noRepeat = action: {
        inherit action;
        repeat = false;
      };

      workspaceBinds =
        lib.range 1 9
        |> lib.concatMap (n: [
          {
            name = "Mod+${toString n}";
            value = act.workspace n;
          }
          {
            name = "Mod+Ctrl+${toString n}";
            value = act.sendToWorkspace n;
          }
        ])
        |> lib.listToAttrs;

      directions = {
        H = "left";
        J = "down";
        K = "up";
        L = "right";
      };

      directionBinds =
        lib.mapAttrs' (key: dir: lib.nameValuePair "Mod+${key}" (act.focus dir)) directions
        // lib.mapAttrs' (key: dir: lib.nameValuePair "Mod+Shift+${key}" (act.move dir)) directions
        // lib.mapAttrs' (key: dir: lib.nameValuePair "Mod+Ctrl+${key}" (act.focusMonitor dir)) directions;

      launchBinds = {
        "Mod+Return" = act.cmd "terminal";
        "Mod+Shift+Return" = act.scratchpadToggle;
        "Mod+Ctrl+Return" = act.scratchpadSend;
        "Mod+Alt+Return" = act.scratchpadRestore;
        "Mod+E" = act.cmd "fileManager";
        "Mod+B" = act.cmd "browser";

        "Mod+Space" = act.cmd "launcher";
        "Mod+V" = act.cmd "clipboard";
        "Mod+S" = act.cmd "settings";
        "Mod+P" = act.cmd "controlCenter";
        "Mod+W" = act.cmd "wallpaper";
        "Mod+Alt+X" = act.cmd "lock";

        "Print" = act.cmd "screenshotRegion";
        "Ctrl+Print" = act.cmd "screenshotScreen";
        "Alt+Print" = act.cmd "screenshotWindow";
      };

      windowBinds = {
        "Mod+Q" = noRepeat act.close;
        "Mod+O" = noRepeat act.overview;
        "F11" = act.fullscreen;
        "Mod+Shift+F" = act.floating;
        "Mod+Shift+X" = act.quit;

        "Mod+D" = act.workspaceStep "next";
        "Mod+U" = act.workspaceStep "prev";
        "Mod+Shift+D" = act.sendToWorkspaceStep "next";
        "Mod+Shift+U" = act.sendToWorkspaceStep "prev";
      };

      mediaBinds = {
        XF86AudioRaiseVolume = locked (act.cmd "volumeUp");
        XF86AudioLowerVolume = locked (act.cmd "volumeDown");
        XF86AudioMute = locked (act.cmd "volumeMute");
        XF86AudioMicMute = locked (act.cmd "micMute");
        XF86MonBrightnessUp = locked (act.cmd "brightnessUp");
        XF86MonBrightnessDown = locked (act.cmd "brightnessDown");
        XF86AudioPlay = locked (act.cmd "mediaPlay");
        XF86AudioNext = locked (act.cmd "mediaNext");
        XF86AudioPrev = locked (act.cmd "mediaPrev");
        "Mod+Alt+J" = locked (act.cmd "mediaPrev");
        "Mod+Alt+K" = locked (act.cmd "mediaPlay");
        "Mod+Alt+L" = locked (act.cmd "mediaNext");

        "Mod+TouchpadScrollDown" = {
          action = act.cmd "volumeUpSmall";
          locked = true;
          compositors = [ "niri" ];
        };
        "Mod+TouchpadScrollUp" = {
          action = act.cmd "volumeDownSmall";
          locked = true;
          compositors = [ "niri" ];
        };
      };

      navigationBinds = {
        "Mod+I" = act.focusColumnEdge "first";
        "Mod+A" = act.focusColumnEdge "last";
        "Mod+Shift+I" = act.moveColumnEdge "first";
        "Mod+Shift+A" = act.moveColumnEdge "last";
        "Mod+Ctrl+D" = act.moveWorkspace "next";
        "Mod+Ctrl+U" = act.moveWorkspace "prev";
        "Mod+Tab" = act.workspaceLast;
        "Mod+BracketLeft" = act.consumeOrExpel "left";
        "Mod+BracketRight" = act.consumeOrExpel "right";
        "Mod+Comma" = act.consume;
        "Mod+Period" = act.expel;
        "Mod+R" = act.cycleWidth false;
        "Mod+Alt+R" = act.cycleWidth true;
        "Mod+Shift+R" = act.cycleHeight;
        "Mod+M" = act.maximize;
        "Mod+F" = act.expandWidth;
        "Mod+C" = act.centerColumn;
        "Mod+Minus" = act.resizeWidth (-0.1);
        "Mod+Equal" = act.resizeWidth 0.1;
        "Mod+Shift+Minus" = act.resizeHeight (-0.1);
        "Mod+Shift+Equal" = act.resizeHeight 0.1;
        "Mod+Alt+F" = act.switchFloating;
        "Mod+Alt+B" = act.toggleTabbed;
        "Mod+Alt+Space" = act.layoutCycle;
        "Mod+Alt+1" = act.layoutSet "scrolling";
        "Mod+Alt+2" = act.layoutSet "dwindle";
        "Mod+Alt+3" = act.layoutSet "master";
        "Mod+Alt+4" = act.layoutSet "stacking";
        "Mod+Shift+C" = act.screencastWindow;
        "Mod+Alt+C" = act.screencastOutput;
        "Mod+Shift+E" = act.screencastClear;
        "Mod+Shift+P" = act.dpmsOff;
        "Mod+Escape" = {
          action = act.inhibitShortcuts;
          repeat = false;
          niriProps.allow-inhibiting = false;
          umbrielProps.allow_when_inhibited = true;
        };
      };

      niriOnly =
        {
          "Mod+Ctrl+R" = "reset-window-height";
          "Mod+Ctrl+C" = "center-visible-columns";
        }
        |> lib.mapAttrs (_: act.niri);

      umbrielOnly = {
        "Mod" = {
          action = act.cmd "launcher";
          compositors = [ "umbriel" ];
        };
        "Alt+Tab" = {
          action = act.cmd "windowSwitcher";
          compositors = [ "umbriel" ];
        };
        "Mod+WheelDown" = {
          action = act.cmd "volumeUpSmall";
          locked = true;
          compositors = [ "umbriel" ];
        };
        "Mod+WheelUp" = {
          action = act.cmd "volumeDownSmall";
          locked = true;
          compositors = [ "umbriel" ];
        };
        "Mod+Shift+Tab" = act.umbriel "scratchpad-focus-next";
        "Mod+Ctrl+Comma" = act.umbriel "column-focus-tab-previous";
        "Mod+Ctrl+Period" = act.umbriel "column-focus-tab-next";
        "Mod+Alt+Comma" = act.umbriel "column-move-tab-previous";
        "Mod+Alt+Period" = act.umbriel "column-move-tab-next";
        "Mod+Shift+B" = act.umbriel "column-toggle-tab-bar";
      };
    in
    {
      options.my.keys.binds = mkOption {
        type = types.attrsOf bindType;
        default = { };
        description = "Keybinds keyed by combo in niri syntax (Mod+Shift+Return).";
      };

      config.my.keys.binds =
        (
          workspaceBinds
          // directionBinds
          // launchBinds
          // windowBinds
          // mediaBinds
          // navigationBinds
          // niriOnly
          // umbrielOnly
        )
        |> lib.mapAttrs (_: mkDefault);
    };
}
