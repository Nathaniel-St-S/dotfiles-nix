{
  flake.modules.spotify = {
    system = { pkgs, ... }: {
      my.allowedUnfreePackages = [ "spotify" ];
      environment.systemPackages = [ pkgs.spotify ];
    };
    home = {
      #noctalia has caffeine for idle inhibit.
      /*
        I have really low timeout on hypridle for these systems, and it get really annoying
        when listening to spotify, because for some reason it does not have an idle inhibitor.
        So this systemd script will just check to see if spotify is running and tell wayland
        not to go to idle.
      */
      # systemd.user.services.spotify-idle-inhibit = {
      #   Unit = {
      #     Description = "Inhibit idle/sleep while Spotify is playing";
      #     After = [ "graphical-session.target" ];
      #     PartOf = [ "graphical-session.target" ];
      #   };
      #   Service = {
      #     ExecStart = toString (
      #       pkgs.writeShellScript "spotify-idle-inhibit" ''
      #         set -euo pipefail
      #         inhibit_pid=""
      #         cleanup() {
      #           [ -n "$inhibit_pid" ] && kill "$inhibit_pid" 2>/dev/null || true
      #         }
      #         trap cleanup EXIT
      #         while true; do
      #           if ${pkgs.playerctl}/bin/playerctl --player=spotify status 2>/dev/null | grep -q Playing; then
      #             if [ -z "$inhibit_pid" ]; then
      #               ${pkgs.systemd}/bin/systemd-inhibit \
      #                 --what=idle:sleep \
      #                 --who=spotify \
      #                 --why="Music playing" \
      #                 sleep infinity &
      #               inhibit_pid=$!
      #             fi
      #           elif [ -n "$inhibit_pid" ]; then
      #             kill "$inhibit_pid" 2>/dev/null || true
      #             inhibit_pid=""
      #           fi
      #           sleep 5
      #         done
      #       ''
      #     );
      #     Restart = "on-failure";
      #     RestartSec = 2;
      #   };
      #   Install.WantedBy = [ "graphical-session.target" ];
      # };
      my.persistence.directories = [
        ".config/spotify"
        ".cache/spotify"
      ];
      # xdg.desktopEntries.spotify = {
      #   name = "Spotify";
      #   genericName = "Music Player";
      #   exec = "spotify %U";
      #   icon = "spotify-client";
      #   type = "Application";
      #   terminal = false;
      #   categories = [
      #     "AudioVideo"
      #     "Audio"
      #     "Music"
      #     "Player"
      #   ];
      #   mimeType = [ "x-scheme-handler/spotify" ];
      # };
    };
  };
}
