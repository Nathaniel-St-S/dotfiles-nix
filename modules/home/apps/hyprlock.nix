_: {
  flake.modules.hyprlock.home =
    { pkgs, config, ... }:
    let
      # I still don't know if shell application or shell script bin is better.
      hyprlock-battery-info = pkgs.writeShellApplication {
        name = "hyprlock-battery-info";
        runtimeInputs = with pkgs; [ coreutils ];
        text = ''
          battery_percentage=$(cat /sys/class/power_supply/BAT0/capacity)
          battery_status=$(cat /sys/class/power_supply/BAT0/status)

          battery_icons=("󰂃" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰁹")
          charging_icon="󰂄"

          icon_index=$((battery_percentage / 10))
          battery_icon=''${battery_icons[icon_index]}

          if [ "$battery_status" = "Charging" ]; then
            battery_icon="$charging_icon"
          fi

          echo "$battery_percentage% $battery_icon"
        '';
      };

      hyprlock-mpris-img = "/tmp/hyprlock-mpris-img";

      hyprlock-music = pkgs.writeShellApplication {
        name = "hyprlock-music";
        runtimeInputs = with pkgs; [
          bc
          curl
          playerctl
          imagemagick
        ];
        text = ''
          if [ $# -eq 0 ]; then
            echo "Usage: $0 --title | --arturl | --artist | --length | --album | --source"
            exit 1
          fi

          get_metadata() {
            key=$1
            playerctl metadata --format "{{ $key }}" 2>/dev/null || true
          }

          get_source_info() {
            trackid=$(get_metadata "mpris:trackid")
            if [[ "$trackid" == *"firefox"* ]]; then
              echo "Zen ◎"
            elif [[ "$trackid" == *"spotify"* ]]; then
              echo "Spotify ♪"
            else
              echo ""
            fi
          }

          case "$1" in
            --title)
              title=$(get_metadata "xesam:title")
              if [ -z "$title" ]; then
                echo ""
              else
                if [ "''${#title}" -gt 20 ]; then
                  echo "''${title:0:20}..."
                else
                  echo "''${title:0:20}"
                fi

              fi
              ;;
            --arturl)
              url=$(get_metadata "mpris:artUrl")
              if [ -z "$url" ]; then
                pageurl=$(get_metadata "xesam:url")
                video_id=$(echo "$pageurl" | grep -oP '(?<=v=)[^&]+' || echo "$pageurl" | grep -oP '(?<=youtu\.be/)[^?]+' || true)
                if [ -n "$video_id" ]; then
                  url="https://img.youtube.com/vi/''${video_id}/maxresdefault.jpg"
                fi
              fi
              if [ -z "$url" ]; then
                echo "dead" > ${hyprlock-mpris-img}
              else
                urlid=$( get_metadata "xesam:url" | tr -d '/: ' | tail -c 12)
                coverfile="/tmp/hyde-mpris-''${urlid:-default}.png"
                if [ ! -s "$coverfile" ]; then
                  if [[ "$url" == file://* ]]; then
                    cp "''${url#file://}" "$coverfile" 2>/dev/null || true
                  else
                    curl -s -L -A "Mozilla/5.0 (X11; Linux x86_64)" "$url" -o "$coverfile" 2>/dev/null || true
                  fi
                  if [[ "$url" == *"youtube.com/vi/"* ]] || [[ "$url" == *"img.youtube.com"* ]]; then
                    convert "$coverfile" -gravity Center -extent 720x720 "$coverfile" 2>/dev/null || true
                  fi
                fi
                if [ -s "$coverfile" ]; then
                  cp "$coverfile" ${hyprlock-mpris-img}
                  echo ${hyprlock-mpris-img}
                else
                  echo "dead" > ${hyprlock-mpris-img}
                  echo ${hyprlock-mpris-img}
                fi
              fi
              ;;
            --artist)
              artist=$(get_metadata "xesam:artist")
              if [ -z "$artist" ]; then
                echo ""
              else
                echo "''${artist:0:30}"
              fi
              ;;
            --length)
              length=$(get_metadata "mpris:length")
              if [ -z "$length" ]; then
                echo ""
              else
                seconds=$(("$length / 1000000"))
                mins=$((seconds / 60))
                secs=$((seconds % 60))
                printf "%d:%02d" "$mins" "$secs"
              fi
              ;;
            --status)
              status=$(playerctl status 2>/dev/null)
              if [[ $status == "Playing" ]]; then
                echo "⏸"
              elif [[ $status == "Paused" ]]; then
                echo "▶"
              else
                echo ""
              fi
              ;;
            --album)
              album=$(playerctl metadata --format "{{ xesam:album }}" 2>/dev/null)
              if [[ -n $album ]]; then
                echo "$album"
              else
                status=$(playerctl status 2>/dev/null)
                if [[ -n $status ]]; then
                  echo "Not album"
                else
                  echo ""
                fi
              fi
              ;;
            --source)
              get_source_info
              ;;
            *)
              echo "Invalid option: $1"
              echo "Usage: $0 --title | --url | --artist | --length | --album | --source"
              exit 1
              ;;
          esac
        '';
      };

      hyprlock-wrapper = pkgs.writeShellApplication {
        name = "hyprlock";
        runtimeInputs = with pkgs; [
          hyprlock
          playerctl
        ];
        text = ''
          if ! playerctl status 2>/dev/null | grep -qE "Playing|Paused"; then
            echo "dead" > ${hyprlock-mpris-img}
            fi
            exec ${pkgs.hyprlock}/bin/hyprlock "$@"
        '';
      };
    in
    {

      home.packages = with pkgs; [
        playerctl
        hyprlock-battery-info
        hyprlock-music
        hyprlock-wrapper
      ];

      programs.hyprlock = {
        enable = true;
        package = hyprlock-wrapper;

        settings = {

          background = [
            {
              path = "${config.xdg.cacheHome}/current-wallpaper";
              blur_size = 15;
              blur_passes = 2;
              brightness = 0.33;
            }
          ];

          # Password field
          input-field = [
            {
              monitor = "";
              size = "250, 50";
              outline_thickness = 0;
              dots_size = 0.1;
              dots_spacing = 0.3;
              inner_color = "rgba(141316FF)";
              font_color = "rgba(FFFFFFDD)";
              fade_on_empty = true;
              position = "0, -360";
              halign = "center";
              valign = "center";
            }
          ];

          image = [
            # Music Album Art
            {
              monitor = "";
              path = hyprlock-mpris-img;
              size = 80;
              rounding = 5;
              rotate = 0;
              reload_time = 1;
              reload_cmd = "hyprlock-music --arturl";
              position = "-155, -490";
              halign = "center";
              valign = "center";
              zindex = 5;
            }
          ];

          label = [
            # Clock - Hour
            {
              monitor = "";
              text = ''cmd[update:1000] echo -e "$(date +"%H")"'';
              color = "rgba(FFFFFFDD)";
              font_size = 130;
              font_family = "Pacifico Regular Bold";
              position = "0, -240";
              halign = "center";
              valign = "top";
            }
            # Clock - Minutes
            {
              monitor = "";
              text = ''cmd[update:1000] echo -e "$(date +"%M")"'';
              color = "rgba(FFFFFFDD)";
              font_size = 130;
              font_family = "Pacifico Regular Bold";
              position = "0, -400";
              halign = "center";
              valign = "top";
            }
            # Date
            {
              monitor = "";
              text = ''cmd[update:5000] date +"%A, %B %d"'';
              color = "rgba(FFFFFFDD)";
              font_size = 24;
              font_family = "Pacifico Regular";
              position = "0, -120";
              halign = "center";
              valign = "center";
            }
            # Player - Title
            {
              monitor = "";
              text = ''cmd[update:1000] echo "$(hyprlock-music --title)"'';
              color = "rgba(255, 255, 255, 0.8)";
              font_size = 12;
              font_family = "Maple Mono NF CN";
              position = "855, -490";
              halign = "left";
              valign = "center";
              zindex = 5;
            }

            # Player - Length
            {
              monitor = "";
              text = "cmd[update:1000] hyprlock-music --length";
              color = "rgba(255, 255, 255, 1)";
              font_size = 11;
              font_family = "Maple Mono NF CN";
              position = "-775, -512";
              halign = "right";
              valign = "center";
              zindex = 5;
            }

            # Player - Status
            {
              monitor = "";
              text = ''cmd[update:1000] echo "$(hyprlock-music --status)"'';
              color = "rgba(255, 255, 255, 1)";
              font_size = 12;
              font_family = "Maple Mono NF CN";
              position = "-775, -490";
              halign = "right";
              valign = "center";
              zindex = 5;
            }

            # Player - Source
            {
              monitor = "";
              text = ''cmd[update:1000] echo "$(hyprlock-music --source)"'';
              color = "rgba(255, 255, 255, 0.6)";
              font_size = 10;
              font_family = "Maple Mono NF CN";
              position = "855, -460";
              halign = "left";
              valign = "center";
              zindex = 5;
            }
            # Player - Artist
            {
              monitor = "";
              text = ''cmd[update:1000] echo "$(hyprlock-music --artist)"'';
              color = "rgba(255, 255, 255, 0.8)";
              font_size = 10;
              font_family = "Maple Mono NF CN ExtraBold";
              position = "855, -512";
              halign = "left";
              valign = "center";
              zindex = 5;
            }
            # Battery / System Info
            {
              monitor = "";
              text = ''cmd[update:1000] echo -e "$(hyprlock-battery-info)"'';
              color = "rgba(255, 255, 255, 1)";
              font_size = 18;
              font_family = "Pacifico Regular";
              position = "-20, -560";
              halign = "right";
              valign = "center";
            }
          ];
        };
      };
    };
}
