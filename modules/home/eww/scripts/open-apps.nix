{ ... }:
{
  flake.modules.homeManager.eww =
    { pkgs, ... }:
    let

      popup-script = pkgs.writeShellScriptBin "eww-popup" ''

        is_open() {
          eww active-windows 2>/dev/null | grep "$1$"
        }

        start_eww() {
          if ! pidof eww > /dev/null; then
            eww daemon
            sleep 1
          fi
        }

        bar(){
          if is_open "bar"; then
            eww close bar
          else
            eww open bar
          fi
        }

        calendar(){
          if is_open "calendar"; then
            eww close calendar
          else
            eww open calendar
          fi
        }

        dashboard(){
          if is_open "dashboard"; then
            eww close dashboard
          else
            eww open dashboard
          fi
        }

        launcher() {
          if is_open "launcher"; then
            eww close launcher
            return
          fi

          eww-launcher-init

          eww open launcher

          (
            niri msg event-stream 2>/dev/null \
              | grep --line-buffered 'KeyboardFocusChanged' \
              | while IFS= read -r _; do
                  app=$(niri msg --json focused-window 2>/dev/null \
                          | jq -r '.app_id // ""')
                  if [ "$app" != "eww" ]; then
                    eww active-windows 2>/dev/null | grep -q '^launcher$' \
                      && eww close launcher
                    break
                  fi
                done
          ) &
        }

        notification-center() {
          if is_open "notification-center"; then
            eww close notification-center
          else
            eww-notif-mark-read
            eww open notification-center
          fi
        }

        notes() {
          if is_open "notes"; then
            eww close notes
          else
            eww open notes
          fi
        }

        scratchpad() {
          if is_open "scratchpad"; then
            eww close scratchpad
          else
            eww-scratchpad-goto "$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)"
            eww open scratchpad
          fi
        }

        start_eww

        case "$1" in
          bar)         bar   ;;
          launcher)    launcher    ;;
          wifi)        ghostty --class=popup.term -e nmtui ;;
          audio)       ghostty --class=popup.term -e wiremix ;;
          calendar)    calendar    ;;
          dashboard)   dashboard   ;;
          notification-center) notification-center ;;
          notes)      notes      ;;
          scratchpad) scratchpad ;;
        esac
      '';

      open-apps-script = pkgs.writeShellScriptBin "eww-open-apps" ''
        close_dashboard() {
          eww close dashboard 2>/dev/null || true
        }

        case "$1" in
          --zen-browser)
            close_dashboard && zen-beta &
            ;;
          --whatsapp)
            close_dashboard && xdg-open "https://web.whatsapp.com" &
            ;;
          --github)
            close_dashboard && xdg-open "https://github.com" &
            ;;
          --codeberg)
            close_dashboard && xdg-open "https://codeberg.org" &
            ;;
          --nvim)
            close_dashboard && ghostty -e nvim &
            ;;
          --terminal)
            close_dashboard && ghostty &
            ;;
          --spotify)
            close_dashboard && spotify \
              --enable-features=UseOzonePlatform,WaylandWindowDecorations \
              --ozone-platform=wayland %U &
            ;;
        esac
      '';
    in
    {
      home.packages = with pkgs; [
        open-apps-script
        popup-script
        wiremix
      ];
    };
}
