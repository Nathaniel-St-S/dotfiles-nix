_: {
  flake.modules.niri.home =
    { pkgs, ... }:
    {
      xdg.configFile."niri/startup.kdl".text = /* kdl */ ''
        spawn-at-startup "${pkgs.sunsetr}/bin/sunsetr"
        spawn-at-startup "${pkgs.awww}/bin/awww-daemon"
        spawn-sh-at-startup "${pkgs.clipse}/bin/clipse -listen"
        spawn-at-startup "generate-colors"
        hotkey-overlay {
          skip-at-startup
        }
      '';
    };
}
