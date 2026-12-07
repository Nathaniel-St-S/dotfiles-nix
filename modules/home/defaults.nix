_: {
  local.modules.defaults.home =
    {
      config,
      osConfig,
      lib,
      pkgs,
      inputs,
      dlib,
      ...
    }:
    let
      inherit (lib) mkOption types attrNames;
      inherit (cfg) apps;
      cfg = config.my.defaults;

      enum = registry: types.enum (attrNames registry);
      callWith = entry: entry { inherit pkgs inputs; };

      hasDE =
        (osConfig.services.desktopManager.gnome.enable or false)
        || (osConfig.services.desktopManager.plasma6.enable or false)
        || (config.services.desktopManager.cosmic.enable or false)
        || (config.services.desktopManager.budgie.enable or false);
      hasNoctalia = config.programs.noctalia.enable or false;

      screenshot = dlib.apps.screenshotTools.${cfg.screenshot} {
        inherit pkgs inputs;
        screenshots = config.my.screenshots;
      };
      shellCmds = dlib.apps.desktopShells.${cfg.desktopShell} { inherit pkgs inputs; };
      tools = dlib.apps.tools { inherit pkgs; };
    in
    {
      options.my = {
        defaults = {
          terminal = mkOption {
            type = enum dlib.apps.terminals;
            default = "ghostty";
          };
          browser = mkOption {
            type = enum dlib.apps.browsers;
            default = "zen";
          };
          fileManager = mkOption {
            type = enum dlib.apps.fileManagers;
            default = "nautilus";
          };
          desktopShell = mkOption {
            type = enum dlib.apps.desktopShells;
            default = if hasNoctalia then "noctalia" else "none";
            description = "Desktop shell to (optionally) enable if using a window manager";
          };
          screenshot = mkOption {
            type = enum dlib.apps.screenshotTools;
            default =
              if hasDE && !hasNoctalia then
                "native"
              else if hasNoctalia then
                "noctalia"
              else
                "grim";
            description = "Screenshot provider. Defaults to \"native\" on full desktops like GNOME and KDE.";
          };
          shell = mkOption {
            type = types.str;
            default = "nu";
            description = "Command the terminal runs. The login shell is still users.users.<name>.shell.";
          };
          popupClass = mkOption {
            type = types.str;
            default = "popup.term";
            description = "app-id given to floating popup terminals.";
          };
          apps = mkOption {
            type = types.attrs;
            readOnly = true;
            internal = true;
          };
          fullWidthApps = mkOption {
            type = types.listOf types.str;
            default = [ ];
            description = "app-ids that open at full width/extent across scrolling compositors.";
          };
        };

        screenshots = {
          directory = mkOption {
            type = types.str;
            default = "~/Pictures/Screenshots";
          };
          filenamePattern = mkOption {
            type = types.str;
            default = "Screenshot from %Y-%m-%d %H-%M-%S";
          };
          format = mkOption {
            type = types.enum [
              "png"
              "jpeg"
            ];
            default = "png";
          };
          copyToClipboard = mkOption {
            type = types.bool;
            default = true;
          };
          path = mkOption {
            type = types.str;
            readOnly = true;
          };
        };

        commands = mkOption {
          type = types.attrsOf (types.nullOr (types.listOf types.str));
          readOnly = true;
        };

        compositors = mkOption {
          type = types.listOf types.str;
          default = [ ];
          internal = true;
        };
      };

      config = {
        my = {
          defaults = {
            apps = {
              terminal = callWith dlib.apps.terminals.${cfg.terminal};
              browser = callWith dlib.apps.browsers.${cfg.browser};
              fileManager = callWith dlib.apps.fileManagers.${cfg.fileManager};
            };
            fullWidthApps = [ apps.browser.appId ];
          };
          screenshots.path = "${config.my.screenshots.directory}/${config.my.screenshots.filenamePattern}.${config.my.screenshots.format}";
          commands =
            tools
            // shellCmds
            // {
              terminal = apps.terminal.run [ cfg.shell ];
              popupTerminal = apps.terminal.withClass cfg.popupClass [ cfg.shell ];
              browser = [ apps.browser.bin ];
              fileManager = [ apps.fileManager.bin ];
              screenshotRegion = screenshot.commands.region or null;
              screenshotScreen = screenshot.commands.screen or null;
              screenshotWindow = screenshot.commands.window or null;
            };
        };

        xdg.mimeApps.defaultApplications."inode/directory" = lib.mkDefault [ apps.fileManager.desktop ];

        services.udiskie = {
          enable = true;
          settings.program_options.file_manager = apps.fileManager.bin;
        };

        home.sessionVariables = {
          TERMINAL = apps.terminal.name;
          BROWSER = lib.mkForce apps.browser.name;
        };

        home.packages = with pkgs; [
          zip
          unzip
          rsync
        ];

        assertions = [
          {
            assertion =
              screenshot.requires == "all" || lib.all (c: lib.elem c screenshot.requires) config.my.compositors;
            message = ''
              my.defaults.screenshot = "${cfg.screenshot}" only works on: ${lib.concatStringsSep ", " screenshot.requires}.
              Enabled compositors: ${lib.concatStringsSep ", " config.my.compositors}.
            '';
          }
          {
            assertion = cfg.screenshot != "noctalia" || hasNoctalia;
            message = ''
              my.defaults.screenshot = "noctalia" requires programs.noctalia.enable = true.
              On a DE (GNOME/KDE), set my.defaults.screenshot = "native".
            '';
          }
          {
            assertion = cfg.desktopShell != "noctalia" || hasNoctalia;
            message = ''
              my.defaults.desktopShell = "noctalia" requires programs.noctalia.enable = true.
            '';
          }
        ];
      };
    };
}
