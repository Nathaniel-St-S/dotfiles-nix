_: {
  flake.homeManagerModules.clipse =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      clipseConfig = pkgs.writeText "clipse-config.json" ''
        {
            "allowDuplicates": false,
            "historyFile": "clipboard_history.json",
            "maxHistory": 100,
            "logFile": "clipse.log",
            "themeFile": "custom_theme.json",
            "tempDir": "tmp_files",
            "imageDisplay": {
                "type": "kitty",
                "scaleX": 9,
                "scaleY": 9,
                "heightCut": 2
            },
            "keyBindings": {
                "choose": "enter",
                "clearSelected": "S",
                "down": "down",
                "end": "end",
                "filter": "/",
                "home": "home",
                "more": "?",
                "nextPage": "right",
                "prevPage": "left",
                "preview": " ",
                "quit": "q",
                "remove": "x",
                "selectDown": "ctrl+down",
                "selectSingle": "s",
                "selectUp": "ctrl+up",
                "togglePin": "p",
                "togglePinned": "tab",
                "up": "up",
                "yankFilter": "ctrl+s"
            }
        }
      '';
    in
    {
      home = {
        packages = with pkgs; [
          clipse
        ];

        file.".config/wal/templates/colors-clipse.json".text = ''
          {{
           "UseCustomTheme":          true,
           "TitleFore":          "{foreground}",
           "TitleBack":          "{color5}",
           "TitleInfo":          "{color4}",
           "NormalTitle":        "{foreground}",
           "DimmedTitle":        "{color8}",
           "SelectedTitle":      "{color1}",
           "NormalDesc":         "{color8}",
           "DimmedDesc":         "{color8}",
           "SelectedDesc":       "{color1}",
           "StatusMsg":          "{color2}",
           "PinIndicatorColor":  "{color3}",
           "SelectedBorder":     "{color4}",
           "SelectedDescBorder": "{color4}",
           "FilteredMatch":      "{foreground}",
           "FilterPrompt":       "{color2}",
           "FilterInfo":         "{color4}",
           "FilterText":         "{foreground}",
           "FilterCursor":       "{color3}",
           "HelpKey":            "{color8}",
           "HelpDesc":           "{color8}",
           "PageActiveDot":      "{color4}",
           "PageInactiveDot":    "{color8}",
           "DividerDot":         "{color4}",
           "PreviewedText":      "{foreground}",
           "PreviewBorder":      "{color4}"
          }}
        '';

        activation.clipseWalTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          mkdir -p "${config.home.homeDirectory}/.config/clipse"

          if [ ! -f "${config.home.homeDirectory}/.config/clipse/config.json" ]; then
            cp ${clipseConfig} "${config.home.homeDirectory}/.config/clipse/config.json"
            chmod 644 "${config.home.homeDirectory}/.config/clipse/config.json"
          fi

          ln -sf "${config.home.homeDirectory}/.cache/wal/colors-clipse.json" \
                 "${config.home.homeDirectory}/.config/clipse/custom_theme.json"
        '';
      };
    };
}
