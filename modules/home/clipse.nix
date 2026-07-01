_: {
  flake.homeManagerModules.clipse =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      clipseConfig = {
        allowDuplicates = false;
        historyFile = "clipboard_history.json";
        maxHistory = 100;
        logFile = "clipse.log";
        themeFile = "custom_theme.json";
        tempDir = "tmp_files";
        imageDisplay = {
          type = "kitty";
          scaleX = 9;
          scaleY = 9;
          heightCut = 2;
        };
        keyBindings = {
          choose = "enter";
          clearSelected = "S";
          down = "down, j";
          end = "end";
          filter = "/";
          home = "home";
          more = "?";
          nextPage = "right,l";
          prevPage = "left,h";
          preview = "i";
          quit = "q,esc";
          remove = "x";
          selectDown = "ctrl+down,J";
          selectSingle = "s,V";
          selectUp = "ctrl+up,K";
          togglePin = "p";
          togglePinned = "tab";
          up = "up,k";
          yankFilter = "ctrl+s";
        };
      };
    in
    {
      home = {
        packages = with pkgs; [
          clipse
        ];

        file.".config/clipse/config.json".text = builtins.toJSON clipseConfig;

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

          ln -sf "${config.home.homeDirectory}/.cache/wal/colors-clipse.json" \
                 "${config.home.homeDirectory}/.config/clipse/custom_theme.json"
        '';
      };
    };
}
