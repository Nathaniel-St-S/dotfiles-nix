{ ... }:
{
  flake.modules.homeManager.eww =
    { pkgs, ... }:
    let
      workspaces-script = pkgs.writeShellScriptBin "eww-workspace" ''
        workspaces() {
          WORKSPACES=$(niri msg --json workspaces | ${pkgs.jq}/bin/jq 'sort_by(.idx)')
          WINDOWS=$(niri msg --json windows)

          RESULT="(box :class \"works\" :orientation \"v\" :halign \"center\" :valign \"start\" :space-evenly \"false\" :spacing \"6\""

          while IFS= read -r ws; do
            id=$(echo "$ws" | ${pkgs.jq}/bin/jq -r '.id')
            idx=$(echo "$ws" | ${pkgs.jq}/bin/jq -r '.idx')
            focused=$(echo "$ws" | ${pkgs.jq}/bin/jq -r '.is_focused')
            has_windows=$(echo "$WINDOWS" | ${pkgs.jq}/bin/jq -r --argjson id "$id" \
              'map(select(.workspace_id == $id)) | length > 0')

            if [ "$focused" = "true" ]; then
              class="focused"
            elif [ "$has_windows" = "true" ]; then
              class="occupied"
            else
              class="empty"
            fi

            RESULT="$RESULT (button :onclick \"niri msg action focus-workspace $idx\" :class \"ws-btn\" (box :class \"$class\"))"
          done < <(echo "$WORKSPACES" | ${pkgs.jq}/bin/jq -c '.[]')

          RESULT="$RESULT)"
          echo "$RESULT"
        }
        workspaces
        niri msg event-stream | grep --line-buffered "^Workspace focused:" | while read -r _; do
          workspaces
        done
      '';

      battery-script = pkgs.writeShellScriptBin "eww-battery" ''
        bat=/sys/class/power_supply/BAT0/
        per="$(cat "$bat/capacity")"
        status="$(cat "$bat/status")"

        icon() {
          local glyph
          if [ "$status" = "Charging" ]; then
            if   [ "$per" -gt "90" ]; then glyph=$(printf '\ue1a3')   # charging_full
            elif [ "$per" -gt "80" ]; then glyph=$(printf '\uf0a7')   # charging_90
            elif [ "$per" -gt "60" ]; then glyph=$(printf '\uf0a6')   # charging_80
            elif [ "$per" -gt "50" ]; then glyph=$(printf '\uf0a5')   # charging_60
            elif [ "$per" -gt "30" ]; then glyph=$(printf '\uf0a4')   # charging_50
            elif [ "$per" -gt "20" ]; then glyph=$(printf '\uf0a3')   # charging_30
            else                           glyph=$(printf '\uf0a2')   # charging_20
            fi
          else
            if   [ "$per" -gt "90" ]; then glyph=$(printf '\ue1a4')   # battery_full
            elif [ "$per" -gt "80" ]; then glyph=$(printf '\uebd2')   # battery_6_bar
            elif [ "$per" -gt "70" ]; then glyph=$(printf '\uebd4')   # battery_5_bar
            elif [ "$per" -gt "60" ]; then glyph=$(printf '\uebe2')   # battery_4_bar
            elif [ "$per" -gt "40" ]; then glyph=$(printf '\uebdd')   # battery_3_bar
            elif [ "$per" -gt "20" ]; then glyph=$(printf '\uebe0')   # battery_2_bar
            elif [ "$per" -gt "10" ]; then glyph=$(printf '\uebd9')   # battery_1_bar
            elif [ "$per" -gt "0"  ]; then glyph=$(printf '\ue19c')   # battery_alert
            else                           glyph=$(printf '\ue1a6')   # battery_unknown
            fi
          fi
          echo "$glyph"
        }

        percent() {
          echo $per
        }

        [ "$1" = "icon" ] && icon && exit
        [ "$1" = "percent" ] && percent && exit
        exit
      '';

      brightness-script = pkgs.writeShellScriptBin "eww-brightness" ''
        icon() {
          local pct
          pct=$(brightnessctl -m | awk -F, '{print substr($4, 0, length($4)-1)}')
          if   [ "$pct" -le "15" ]; then echo ""
          elif [ "$pct" -le "60" ]; then echo ""
          else                           echo ""
          fi
        }
        [ "$1" = "icon" ] && icon && exit
      '';

      calendar-script = pkgs.writeShellScriptBin "eww-calendar" ''
        month=$(date +%m)
        month=$((month-1))

        echo $month
      '';

      volume-script = pkgs.writeShellScriptBin "eww-volume" ''
        icon() {
          local raw vol muted
          raw=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
          vol=$(echo "$raw" | awk '{printf "%d", $2 * 100}')
          echo "$raw" | grep -q "MUTED" && muted=true || muted=false

          if $muted || [ "$vol" -eq "0" ]; then
            echo ""
          elif [ "$vol" -le "20" ]; then
            echo ""
          else
            echo ""
          fi
        }
        [ "$1" = "icon" ] && icon && exit
      '';

      wifi-script = pkgs.writeShellScriptBin "eww-wifi" ''
        symbol() {
          [ "$(cat "/sys/class/net/w*/operstate")" = down ] && echo "" && exit
          echo ""
        }

        name() {
          nmcli | grep "^wlp" | sed 's/\ connected\ to\ /Connected to /g' | cut -d ':' -f2
        }

        [ "$1" = "icon" ] && symbol && exit
        [ "$1" = "name" ] && name && exit
      '';
    in
    {
      home.packages = [
        brightness-script
        battery-script
        calendar-script
        volume-script
        wifi-script
        workspaces-script
      ];

      systemd.user.services.battery-monitor = {
        Unit = {
          Description = "Battery low notification";
        };
        Service = {
          Type = "oneshot";
          ExecStart = pkgs.writeShellScript "battery-monitor" ''
            bat=/sys/class/power_supply/BAT0
            per=$(cat "$bat/capacity")
            status=$(cat "$bat/status")

            [ "$status" = "Charging" ] && exit 0

            lock_dir=/tmp/battery-notified

            notify_once() {
              local threshold="$1"
              local lock="$lock_dir/''${threshold}"
              mkdir -p "$lock_dir"
              if [ ! -f "$lock" ]; then
                touch "$lock"
                ${pkgs.libnotify}/bin/notify-send \
                  -a "Battery" \
                  -u critical \
                  -i "battery-low" \
                  "Battery Low" "Connect Charger (''${per}%)"
              fi
            }

            if [ "$per" -gt 20 ]; then
              rm -rf "$lock_dir"
              exit 0
            fi

            if   [ "$per" -le 5  ]; then
              notify_once "5"
            elif [ "$per" -le 10 ]; then
              notify_once "10"
            elif [ "$per" -le 20 ]; then
              notify_once "20"
            fi
          '';
        };
      };

      systemd.user.timers.battery-monitor = {
        Unit = {
          Description = "Battery monitor timer";
        };
        Timer = {
          OnBootSec = "1min";
          OnUnitActiveSec = "1min";
          Unit = "battery-monitor.service";
        };
        Install = {
          WantedBy = [ "timers.target" ];
        };
      };
    };
}
