{ lib }:
let
  noctaliaMsg =
    args:
    [
      "noctalia"
      "msg"
    ]
    ++ args;
in
{
  terminals = {
    ghostty =
      { pkgs, ... }:
      let
        package = pkgs.ghostty;
        bin = lib.getExe package;
      in
      {
        inherit package bin;
        name = "ghostty";
        appId = "com.mitchellh.ghostty";
        noctaliaTemplate = "ghostty";
        noctaliaThemeFile = ".config/ghostty/themes/noctalia";
        run =
          cmd:
          [
            bin
            "-e"
          ]
          ++ cmd;
        withClass =
          class: cmd:
          [
            bin
            "--class=${class}"
            "-e"
          ]
          ++ cmd;
      };

    kitty =
      { pkgs, ... }:
      let
        package = pkgs.kitty;
        bin = lib.getExe package;
      in
      {
        inherit package bin;
        name = "kitty";
        appId = "kitty";
        noctaliaTemplate = "kitty";
        noctaliaThemeFile = ".config/kitty/themes/noctalia.conf";
        run =
          cmd:
          [
            bin
            "--"
          ]
          ++ cmd;
        withClass =
          class: cmd:
          [
            bin
            "--class"
            class
            "--"
          ]
          ++ cmd;
      };
  };

  browsers = {
    zen =
      { pkgs, inputs, ... }:
      let
        package = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta;
      in
      {
        inherit package;
        name = "zen-beta";
        bin = "${package}/bin/zen-beta";
        appId = "zen-beta";
      };
  };

  fileManagers = {
    nautilus =
      { pkgs, ... }:
      let
        package = pkgs.nautilus;
      in
      {
        inherit package;
        name = "nautilus";
        bin = "${package}/bin/nautilus";
        appId = "org.gnome.Nautilus";
        desktop = "org.gnome.Nautilus.desktop";
        noctaliaTemplate = null;
        noctaliaThemeFile = null;
      };

    luciole =
      { pkgs, inputs, ... }:
      let
        package = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
      in
      {
        inherit package;
        name = "luciole";
        bin = lib.getExe package;
        appId = "dev.noctalia.luciole";
        desktop = "luciole.desktop";
        noctaliaTemplate = "luciole";
        noctaliaThemeFile = ".config/luciole/noctalia.toml";
      };
  };

  desktopShells = {
    noctalia = _: {
      launcher = noctaliaMsg [
        "panel-toggle"
        "launcher"
      ];
      clipboard = noctaliaMsg [
        "panel-toggle"
        "clipboard"
      ];
      settings = noctaliaMsg [ "settings-toggle" ];
      controlCenter = noctaliaMsg [
        "panel-toggle"
        "control-center"
      ];
      wallpaper = noctaliaMsg [
        "panel-toggle"
        "wallpaper"
      ];
      windowSwitcher = noctaliaMsg [ "window-switcher" ];
      lock = noctaliaMsg [
        "session"
        "lock"
      ];
    };
    none = _: { };
  };

  screenshotTools = {
    native = _: {
      requires = "all";
      commands = { };
    };

    noctalia = _: {
      requires = "all";
      commands = {
        region = noctaliaMsg [ "screenshot-region" ];
        screen = noctaliaMsg [ "screenshot-fullscreen" ];
        window = noctaliaMsg [ "screenshot-window" ];
      };
    };

    niri = _: {
      requires = [ "niri" ];
      commands = {
        region = [
          "niri"
          "msg"
          "action"
          "screenshot"
        ];
        screen = [
          "niri"
          "msg"
          "action"
          "screenshot-screen"
        ];
        window = [
          "niri"
          "msg"
          "action"
          "screenshot-window"
        ];
      };
    };

    grim =
      { pkgs, screenshots, ... }:
      let
        script =
          name: capture:
          "${pkgs.writeShellScript name ''
            set -eu
            export PATH=${
              lib.makeBinPath [
                pkgs.grim
                pkgs.slurp
                pkgs.wl-clipboard
                pkgs.libnotify
                pkgs.coreutils
              ]
            }:$PATH
            dir=${lib.escapeShellArg screenshots.directory}
            case "$dir" in "~"*) dir="$HOME''${dir#\~}" ;; esac
            mkdir -p "$dir"
            file="$dir/$(date +${lib.escapeShellArg screenshots.filenamePattern}).${screenshots.format}"
            ${capture}
            ${lib.optionalString screenshots.copyToClipboard ''wl-copy --type image/${screenshots.format} < "$file"''}
            notify-send -i "$file" "Screenshot saved" "$file"
          ''}";
      in
      {
        requires = "all";
        commands = {
          region = [
            (script "screenshot-region" ''
              geometry=$(slurp) || exit 0
              grim -t ${screenshots.format} -g "$geometry" "$file"
            '')
          ];
          screen = [
            (script "screenshot-screen" ''
              grim -t ${screenshots.format} "$file"
            '')
          ];
        };
      };
  };

  tools =
    { pkgs, ... }:
    let
      wpctl = "${pkgs.wireplumber}/bin/wpctl";
      playerctl = "${pkgs.playerctl}/bin/playerctl";
      brightnessctl = "${pkgs.brightnessctl}/bin/brightnessctl";
    in
    {
      volumeUp = [
        wpctl
        "set-volume"
        "@DEFAULT_AUDIO_SINK@"
        "0.05+"
      ];
      volumeDown = [
        wpctl
        "set-volume"
        "@DEFAULT_AUDIO_SINK@"
        "0.05-"
      ];
      volumeUpSmall = [
        wpctl
        "set-volume"
        "@DEFAULT_AUDIO_SINK@"
        "0.02+"
      ];
      volumeDownSmall = [
        wpctl
        "set-volume"
        "@DEFAULT_AUDIO_SINK@"
        "0.02-"
      ];
      volumeMute = [
        wpctl
        "set-mute"
        "@DEFAULT_AUDIO_SINK@"
        "toggle"
      ];
      micMute = [
        wpctl
        "set-mute"
        "@DEFAULT_AUDIO_SOURCE@"
        "toggle"
      ];
      brightnessUp = [
        brightnessctl
        "--class=backlight"
        "set"
        "+5%"
      ];
      brightnessDown = [
        brightnessctl
        "--class=backlight"
        "set"
        "5%-"
      ];
      mediaPlay = [
        playerctl
        "play-pause"
      ];
      mediaNext = [
        playerctl
        "next"
      ];
      mediaPrev = [
        playerctl
        "previous"
      ];
    };
}
