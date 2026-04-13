{ ... }:
let
  mkScripts =
    { pkgs, username }:
    let
      quotes-json = pkgs.writeText "eww-quotes.json" (builtins.readFile ./assets/quotes.json);
    in
    {
      # ── Bar ─────────────────────────────────────────────────────────────
      eww-workspace = pkgs.writeShellScriptBin "eww-workspace" ''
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
            if [ "$focused" = "true" ]; then class="focused"
            elif [ "$has_windows" = "true" ]; then class="occupied"
            else class="empty"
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

      eww-battery = pkgs.writeShellScriptBin "eww-battery" ''
        bat=/sys/class/power_supply/BAT0/
        per="$(cat "$bat/capacity")"
        status="$(cat "$bat/status")"
        icon() {
          local glyph
          if [ "$status" = "Charging" ]; then
            if   [ "$per" -gt "90" ]; then glyph=$(printf '\ue1a3')
            elif [ "$per" -gt "80" ]; then glyph=$(printf '\uf0a7')
            elif [ "$per" -gt "60" ]; then glyph=$(printf '\uf0a6')
            elif [ "$per" -gt "50" ]; then glyph=$(printf '\uf0a5')
            elif [ "$per" -gt "30" ]; then glyph=$(printf '\uf0a4')
            elif [ "$per" -gt "20" ]; then glyph=$(printf '\uf0a3')
            else                           glyph=$(printf '\uf0a2')
            fi
          else
            if   [ "$per" -gt "90" ]; then glyph=$(printf '\ue1a4')
            elif [ "$per" -gt "80" ]; then glyph=$(printf '\uebd2')
            elif [ "$per" -gt "70" ]; then glyph=$(printf '\uebd4')
            elif [ "$per" -gt "60" ]; then glyph=$(printf '\uebe2')
            elif [ "$per" -gt "40" ]; then glyph=$(printf '\uebdd')
            elif [ "$per" -gt "20" ]; then glyph=$(printf '\uebe0')
            elif [ "$per" -gt "10" ]; then glyph=$(printf '\uebd9')
            elif [ "$per" -gt "0"  ]; then glyph=$(printf '\ue19c')
            else                           glyph=$(printf '\ue1a6')
            fi
          fi
          echo "$glyph"
        }
        percent() { echo $per; }
        [ "$1" = "icon"    ] && icon    && exit
        [ "$1" = "percent" ] && percent && exit
      '';

      eww-brightness = pkgs.writeShellScriptBin "eww-brightness" ''
        icon() {
          local pct glyph
          pct=$(brightnessctl -m | awk -F, '{print substr($4, 0, length($4)-1)}')
          if   [ "$pct" -le "15" ]; then glyph=$(printf '\uf7e8')
          elif [ "$pct" -le "60" ]; then glyph=$(printf '\ue1ae')
          else                           glyph=$(printf '\ue3ac')
          fi
          echo "$glyph"
        }
        [ "$1" = "icon" ] && icon && exit
      '';

      eww-calendar = pkgs.writeShellScriptBin "eww-calendar" ''
        month=$(date +%m)
        month=$((month-1))
        echo $month
      '';

      eww-volume = pkgs.writeShellScriptBin "eww-volume" ''
        icon() {
          local raw vol muted glyph
          raw=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
          vol=$(echo "$raw" | awk '{printf "%d", $2 * 100}')
          echo "$raw" | grep -q "MUTED" && muted=true || muted=false
          if $muted || [ "$vol" -eq "0" ]; then glyph=$(printf '\ue04f')
          elif [ "$vol" -le "40" ];        then glyph=$(printf '\ue04d')
          else                                  glyph=$(printf '\ue050')
          fi
          echo "$glyph"
        }
        [ "$1" = "icon" ] && icon && exit
      '';

      eww-wifi = pkgs.writeShellScriptBin "eww-wifi" ''
        vpn_connected() {
          if command -v mullvad &>/dev/null; then
            mullvad status 2>/dev/null | grep -q "^Connected"
          else
            ip link show 2>/dev/null | grep -qE "^[0-9]+: (tun|wg|vpn)[0-9]+.*UP"
          fi
        }

        vpn_label() {
          if command -v mullvad &>/dev/null && mullvad status 2>/dev/null | grep -q "^Connected"; then
            mullvad status 2>/dev/null \
              | grep "Visible location" \
              | sed 's/\. IPv4.*//' \
              | cut -d':' -f2- \
              | xargs
          else
            ip link show 2>/dev/null | grep -oE "(tun|wg|vpn)[0-9]+" | head -1
          fi
        }

        symbol() {
          local state
          state="$(cat /sys/class/net/w*/operstate 2>/dev/null | head -1)"
          if [ "$state" = "down" ] || [ -z "$state" ]; then
            printf '\ue1da\n' && return
          fi
          if vpn_connected; then
            printf '\ue1d8\n'
          else
            printf '\uf067\n'
          fi
        }

        name() {
          local ssid
          ssid="$(nmcli -t -f active,ssid dev wifi 2>/dev/null \
            | grep '^yes' | cut -d':' -f2)"
          [ -n "$ssid" ] && echo "Connected to $ssid"
          if vpn_connected; then
            local loc
            loc="$(vpn_label)"
            [ -n "$loc" ] && echo "($loc)"
          fi
        }

        [ "$1" = "icon" ] && symbol && exit
        [ "$1" = "name" ]  && name   && exit
      '';

      eww-vpn-toggle = pkgs.writeShellScriptBin "eww-vpn-toggle" ''
        vpn_connected() {
          if command -v mullvad &>/dev/null; then
            mullvad status 2>/dev/null | grep -q "^Connected"
          else
            ip link show 2>/dev/null | grep -qE "^[0-9]+: (tun|wg|vpn)[0-9]+.*UP"
          fi
        }

        if vpn_connected; then
          mullvad disconnect
        else
          mullvad connect
        fi
      '';
      # ── Generate colors ──────────────────────────────────────────────────
      eww-generate-colors = pkgs.writeShellScriptBin "eww-generate-colors" ''
                log=/tmp/eww-colors.log
                echo "Generating eww colors at $(date)" >> "$log"
                if [ ! -f "$HOME/.cache/wal/colors.sh" ]; then
                  echo "ERROR: ~/.cache/wal/colors.sh not found!" >> "$log"; exit 1
                fi
                source "$HOME/.cache/wal/colors.sh"
                mkdir -p "$HOME/.config/eww"
                cat > "$HOME/.config/eww/colors.css" << CSSEOF
        /* Pywal colors for eww */
        @define-color background ''${background};
        @define-color foreground ''${foreground};
        @define-color cursor     ''${cursor};
        @define-color color0     ''${color0};
        @define-color color1     ''${color1};
        @define-color color2     ''${color2};
        @define-color color3     ''${color3};
        @define-color color4     ''${color4};
        @define-color color5     ''${color5};
        @define-color color6     ''${color6};
        @define-color color7     ''${color7};
        @define-color color8     ''${color8};
        @define-color color9     ''${color9};
        @define-color color10    ''${color10};
        @define-color color11    ''${color11};
        @define-color color12    ''${color12};
        @define-color color13    ''${color13};
        @define-color color14    ''${color14};
        @define-color color15    ''${color15};
        CSSEOF
                echo "eww colors generated" >> "$log"
      '';

      # ── Launcher ─────────────────────────────────────────────────────────
      eww-launcher-init = pkgs.writeShellScriptBin "eww-launcher-init" ''
        cache=/tmp/eww-launcher-cache.tsv
        IFS=: read -ra xdg_dirs <<< "''${XDG_DATA_DIRS}:''${HOME}/.local/share"
        {
          declare -A seen
          for base in "''${xdg_dirs[@]}"; do
            dir="$base/applications"
            [ -d "$dir" ] || continue
            for f in "$dir"/*.desktop; do
              [ -f "$f" ] || continue
              type=$(grep -m1 '^Type='      "$f" | cut -d= -f2-)
              [ "$type" = "Application" ]  || continue
              no=$(grep   -m1 '^NoDisplay=' "$f" | cut -d= -f2-)
              [ "$no"   = "true"         ] && continue
              name=$(grep -m1 '^Name='      "$f" | cut -d= -f2-)
              [ -z "$name" ] && continue
              [ "''${seen[$name]+_}" ] && continue
              seen["$name"]=1
              printf '%s\t%s\n' "$name" "$(basename "$f" .desktop)"
            done
          done
        } | sort -t$'\t' -k1,1 > "$cache"
        eww-launcher-search ""
      '';

      eww-launcher-search = pkgs.writeShellScriptBin "eww-launcher-search" ''
        query="$1"
        cache=/tmp/eww-launcher-cache.tsv
        out=/tmp/eww-launcher-apps
        printf '%s' "$query" > /tmp/eww-launcher-query
        [ -f "$cache" ] || { eww-launcher-init; exit; }
        if [ -n "$query" ]; then
          results=$(fzf --filter="$query" --nth=1 --delimiter=$'\t' --no-sort \
                      < "$cache" | head -20)
        else
          results=$(head -20 "$cache")
        fi
        if [ -z "$results" ]; then
          printf '%s\n' '(label :class "launcher-empty" :text "No results" :halign "center")' > "$out"
          : > /tmp/eww-launcher-first
          exit 0
        fi
        printf "%s\n" "$results" | head -1 | cut -f2 > /tmp/eww-launcher-first
        buf='(box :orientation "v" :space-evenly false :spacing 2'
        while IFS=$'\t' read -r name desktop; do
          [ -z "$name" ] && continue
          safe=$(printf '%s' "$name" | tr -d '\n\r' | sed 's/\\/\\\\/g; s/"/\\"/g')
          buf="$buf (button :class \"launcher-app\" :onclick \"eww-launch-app $desktop\" \
               (label :class \"launcher-app-name\" :halign \"start\" :limit-width 48 :text \"$safe\"))"
        done <<< "$results"
        buf="$buf)"
        printf '%s\n' "$buf" > "$out"
      '';

      eww-launcher-accept = pkgs.writeShellScriptBin "eww-launcher-accept" ''
        query=$(cat /tmp/eww-launcher-query 2>/dev/null | tr -d '[:space:]')
        if [ -z "$query" ]; then eww close launcher; exit 0; fi
        first=$(cat /tmp/eww-launcher-first 2>/dev/null | tr -d '[:space:]')
        [ -z "$first" ] && exit 0
        eww-launch-app "$first"
      '';

      eww-launcher-listen = pkgs.writeShellScriptBin "eww-launcher-listen" ''
        out=/tmp/eww-launcher-apps
        touch "$out"
        cat "$out"
        ${pkgs.inotify-tools}/bin/inotifywait -q -m -e close_write "$out" 2>/dev/null \
          | while IFS= read -r _; do cat "$out"; done
      '';

      eww-launch-app = pkgs.writeShellScriptBin "eww-launch-app" ''
        desktop="$1"
        eww close launcher 2>/dev/null || true
        IFS=: read -ra xdg_dirs <<< "''${XDG_DATA_DIRS}:''${HOME}/.local/share"
        for base in "''${xdg_dirs[@]}"; do
          f="$base/applications/$desktop.desktop"
          [ -f "$f" ] || continue
          exec_line=$(grep -m1 '^Exec=' "$f" | cut -d= -f2- | sed 's/ *%[a-zA-Z]//g')
          terminal=$(grep  -m1 '^Terminal=' "$f" | cut -d= -f2-)
          if [ "$terminal" = "true" ]; then
            nohup ghostty -e sh -c "$exec_line" >/dev/null 2>&1 &
          else
            nohup sh -c "$exec_line" >/dev/null 2>&1 &
          fi
          disown; break
        done
      '';

      # ── Dashboard ────────────────────────────────────────────────────────
      eww-music = pkgs.writeShellScriptBin "eww-music" ''
        Cover=/tmp/cover.png
        bkpCover="$HOME/.config/eww/assets/fallback.png"
        mpddir=~/Music
        cp "$bkpCover" /tmp/cover-default.png 2>/dev/null || true
        get_player() {
          local players; players=$(playerctl -l 2>/dev/null)
          if echo "$players" | grep -qi "spotify"; then echo "$(echo "$players" | grep -i spotify | head -1)"
          elif echo "$players" | grep -qi "mpd"; then echo "mpd"
          else echo "$players" | head -1; fi
        }
        Control=$(get_player)
        if [ -z "$Control" ]; then
          case "$1" in
            title)      echo "Nothing Playing" ;;
            artist)     echo "Offline" ;;
            album)      echo "Album" ;;
            status)     echo "Stopped" ;;
            statusicon) echo "" ;;
            player)     echo "none" ;;
            coverloc)   cp "$bkpCover" /tmp/cover-default.png; echo "/tmp/cover-default.png" ;;
            time)       echo "0:00" ;;
            length)     echo "0:00" ;;
            percent)    echo "0" ;;
            playlist)   echo "0/0" ;;
          esac
          exit 0
        fi
        title()      { local t; t=$(playerctl --player="$Control" metadata --format "{{title}}"  2>/dev/null); echo "''${t:-Nothing Playing}"; }
        artist()     { local a; a=$(playerctl --player="$Control" metadata --format "{{artist}}" 2>/dev/null); echo "''${a:-Offline}"; }
        album()      { local a; a=$(playerctl --player="$Control" metadata --format "{{album}}"  2>/dev/null); echo "''${a:-Album}"; }
        status()     { local s; s=$(playerctl --player="$Control" status 2>/dev/null); echo "''${s:-Stopped}"; }
        statusicon() {
          local s; s=$(playerctl --player="$Control" status 2>/dev/null)
          case "$s" in Playing) echo "" ;; Paused) echo "" ;; *) echo "" ;; esac
        }
        cover() {
          local albumart trackid coverfile
          albumart=$(playerctl --player="$Control" metadata mpris:artUrl 2>/dev/null)
          trackid=$(playerctl --player="$Control" metadata mpris:trackid 2>/dev/null | tr -d '/: ' | tail -c 16)
          coverfile="/tmp/cover-''${trackid:-default}.png"
          if [ -n "$albumart" ]; then
            if [ ! -s "$coverfile" ]; then
              curl -s -L -A "Mozilla/5.0 (X11; Linux x86_64)" "$albumart" --output "$coverfile"
              [ -s "$coverfile" ] || { cp "$bkpCover" /tmp/cover-default.png; coverfile="/tmp/cover-default.png"; }
            fi
          else cp "$bkpCover" /tmp/cover-default.png; coverfile="/tmp/cover-default.png"; fi
          echo "$coverfile"
        }
        ctime()   { local t; t=$(playerctl --player="$Control" position --format "{{ duration(position) }}" 2>/dev/null); echo "''${t:-0:00}"; }
        clength() { local l; l=$(playerctl --player="$Control" metadata --format "{{ duration(mpris:length) }}" 2>/dev/null); echo "''${l:-0:00}"; }
        percent() {
          local pos len pct
          pos=$(playerctl --player="$Control" position 2>/dev/null)
          len=$(playerctl --player="$Control" metadata mpris:length 2>/dev/null)
          if [ -n "$pos" ] && [ -n "$len" ] && [ "$len" != "0" ]; then
            pct=$(awk "BEGIN {printf \"%.0f\", ($pos / ($len / 1000000)) * 100}")
            echo $(( pct > 100 ? 100 : pct < 0 ? 0 : pct ))
          else echo "0"; fi
        }
        playlist() { local n; n=$(playerctl --player="$Control" metadata xesam:trackNumber 2>/dev/null); echo "''${n:-0}"; }
        mpccover() { ffmpeg -i "$mpddir/$(mpc current -f %file%)" "''${Cover}" -y 2>/dev/null || cp "$bkpCover" "$Cover"; echo "$Cover"; }
        case "$1" in
          next)       playerctl --player="$Control" next ;;
          previous)   playerctl --player="$Control" previous ;;
          toggle)     playerctl --player="$Control" play-pause ;;
          title)      title ;;
          artist)     artist ;;
          album)      album ;;
          status)     status ;;
          statusicon) statusicon ;;
          player)     echo "$Control" ;;
          coverloc)   if echo "$Control" | grep -qi "mpd"; then mpccover; else cover; fi ;;
          showcover)  cover | xargs feh ;;
          time)       ctime ;;
          length)     clength ;;
          percent)    percent ;;
          playlist)   playlist ;;
        esac 2>/dev/null
      '';

      eww-song-duration = pkgs.writeShellScriptBin "eww-song-duration" ''
        players=$(playerctl -l 2>/dev/null)
        if [ -z "$players" ]; then
          mpc status 2>/dev/null | grep "%)" | awk '{ print $4 }' | awk -F% '{ print $1 }' | awk 'sub(/^.{1}/,"")' || echo "0"
          exit 0
        fi
        if echo "$players" | grep -qi "spotify"; then Control=$(echo "$players" | grep -i spotify | head -1)
        elif echo "$players" | grep -qi "mpd"; then Control="mpd"
        else Control=$(echo "$players" | head -1); fi
        pos=$(playerctl --player="$Control" position 2>/dev/null)
        len=$(playerctl --player="$Control" metadata mpris:length 2>/dev/null)
        if [ -n "$pos" ] && [ -n "$len" ] && [ "$len" != "0" ]; then
          awk "BEGIN {
            pct = ($pos / ($len / 1000000)) * 100
            if (pct > 100) pct = 100
            if (pct < 0)   pct = 0
            printf \"%.0f\", pct
          }"
        else echo "0"; fi
      '';

      eww-pfp = pkgs.writeShellScriptBin "eww-pfp" ''
        dir="$HOME/.config/eww/assets"
        bkpProfile="$dir/fallback-profile.png"
        profile=$(find "$dir" -maxdepth 1 -regextype posix-extended \
          -regex ".*/${username}-profile\.(png|jpg|jpeg|webp)" | head -1)
        if [ -z "$profile" ]; then echo "$bkpProfile"; else echo "$profile"; fi
      '';

      eww-quotes = pkgs.writeShellScriptBin "eww-quotes" ''
        QUOTES_FILE="${quotes-json}"
        CACHE_QUOTE="/tmp/eww-quote.txt"
        CACHE_AUTHOR="/tmp/eww-author.txt"
        pick_quote() {
          total=$(jq 'length' "$QUOTES_FILE")
          while true; do
            num=$((RANDOM % total))
            text=$(jq -r ".[$num].text // empty" "$QUOTES_FILE")
            author=$(jq -r ".[$num].author // \"Unknown\"" "$QUOTES_FILE")
            [ -n "$text" ] && break
          done
          printf '%s' "$text"   > "$CACHE_QUOTE"
          printf '%s' "$author" > "$CACHE_AUTHOR"
        }
        if [ ! -f "$CACHE_QUOTE" ] || [ ! -s "$CACHE_QUOTE" ]; then pick_quote; fi
        case "$1" in
          quote)  pick_quote; eww update quote_author="$(cat "$CACHE_AUTHOR")"; cat "$CACHE_QUOTE" ;;
          author) [ ! -f "$CACHE_AUTHOR" ] && pick_quote; cat "$CACHE_AUTHOR" ;;
          update) pick_quote ;;
        esac
      '';

      eww-sys-info = pkgs.writeShellScriptBin "eww-sys-info" ''
        PREV_TOTAL=0; PREV_IDLE=0; cpuFile="/tmp/.cpu_usage"
        get_cpu() {
          if [[ -f "''${cpuFile}" ]]; then
            fileCont=$(cat "''${cpuFile}")
            PREV_TOTAL=$(echo "''${fileCont}" | head -n 1)
            PREV_IDLE=$(echo "''${fileCont}" | tail -n 1)
          fi
          CPU=(`cat /proc/stat | grep '^cpu '`); unset CPU[0]; IDLE=''${CPU[4]}; TOTAL=0
          for VALUE in "''${CPU[@]:0:4}"; do let "TOTAL=$TOTAL+$VALUE"; done
          if [[ "''${PREV_TOTAL}" != "" ]] && [[ "''${PREV_IDLE}" != "" ]]; then
            let "DIFF_IDLE=$IDLE-$PREV_IDLE"
            let "DIFF_TOTAL=$TOTAL-$PREV_TOTAL"
            let "DIFF_USAGE=(1000*($DIFF_TOTAL-$DIFF_IDLE)/$DIFF_TOTAL+5)/10"
            echo "''${DIFF_USAGE}"
          else echo "?"; fi
          echo "''${TOTAL}" > "''${cpuFile}"; echo "''${IDLE}" >> "''${cpuFile}"
        }
        get_mem()    { printf "%.0f\n" $(free -m | grep Mem | awk '{print ($3/$2)*100}'); }
        get_bat()    { BAT=$(ls /sys/class/power_supply | grep BAT | head -n 1); cat /sys/class/power_supply/''${BAT}/capacity; }
        get_bright() { brightnessctl -m -d amdgpu_bl0 | awk -F, '{print substr($4, 0, length($4)-1)}' | tr -d '%'; }
        get_vol()    { amixer -D pulse sget Master | grep 'Left:' | awk -F'[][]' '{ print $2 }' | tr -d '%'; }
        if [[ "$1" == "--cpu" ]];   then get_cpu
        elif [[ "$1" == "--mem" ]]; then get_mem
        elif [[ "$1" == "--bat" ]]; then get_bat
        elif [[ "$1" == "--bri" ]]; then get_bright
        elif [[ "$1" == "--vol" ]]; then get_vol; fi
      '';

      eww-task = pkgs.writeShellScriptBin "eww-task" ''
        case $1 in
          up)
            time="$(${pkgs.procps}/bin/uptime -p)"
            time="''${time/up }"
            time="''${time/ day,/d}"
            time="''${time/ days,/d}"
            time="''${time/ hours,/h}"
            time="''${time/ minutes/m}"
            echo ''${time:-'less than a minute'}
            ;;
          cpuavg)
            grep 'cpu ' /proc/stat | awk '{usage=($2+$4)*100/($2+$4+$5)} END {print usage "%"}' ;;
          disk)
            df -h / | tail -n -1 | awk '{ print $3" / "$4 }' ;;
          mem)
            while IFS=":" read -r a b; do
              case $a in
                "MemTotal")  ((mem_used+=''${b/kB})); mem_total="''${b/kB}" ;;
                "Shmem")     ((mem_used+=''${b/kB})) ;;
                "MemFree" | "Buffers" | "Cached" | "SReclaimable")
                  mem_used="$((mem_used-=''${b/kB}))" ;;
              esac
            done < /proc/meminfo
            echo "$((mem_used / 1024))kb / $((mem_total / 1024))kb" ;;
        esac
      '';

      eww-todo = pkgs.writeShellScriptBin "eww-todo" ''
        todo="$(todo.sh list | head -n -2 | sed -e '/[0-9]\+[[:blank:]]x/d' -e 's/\x1B\[[0-9;]*[JKmsu]//g;/. x 2/d')"
        aprinum=$(echo "$todo" | grep "^[[:digit:]]*[[:blank:]](A).*$" | wc -l)
        otherprinum=$(echo "$todo" | grep -v "^[[:digit:]]*[[:blank:]](A).*$" | wc -l)
        case $1 in
          apri)        echo "$todo" | grep "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g' ;;
          aprinum)     echo $aprinum ;;
          otherpri)    echo "$todo" | grep -v "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g' ;;
          otherprinum) echo $otherprinum ;;
          adaptive)
            if [ "$aprinum" -gt 0 ]; then
              echo "$todo" | grep "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g'
            elif [ "$otherprinum" -gt 0 ]; then
              echo "$todo" | grep -v "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g'
            else echo ""; fi ;;
          adaptivenum)
            if [ "$aprinum" -gt 0 ]; then echo $aprinum
            elif [ "$otherprinum" -gt 0 ]; then echo $otherprinum
            else echo "0"; fi ;;
          totnum)      echo "$todo" | wc -l ;;
          appoint)
            base="$(calcurse -n | tail -n +2)"
            base="''${base#"''${base%%[![:space:]]*}"}"
            echo "''${base##*] }" ;;
          appoint-time)
            base="$(calcurse -n | tail -n +2)"
            time_left="''${base#*[}"
            echo "''${time_left%]*}" | sed -E 's/([[:digit:]]+):0?([[:digit:]]+)/\1h \2min/' ;;
        esac
      '';

      eww-weather = pkgs.writeShellScriptBin "eww-weather" ''
        cache_dir="$HOME/.cache/eww/weather"
        cache_weather_stat="''${cache_dir}/weather-stat"
        cache_weather_degree="''${cache_dir}/weather-degree"
        cache_weather_hex="''${cache_dir}/weather-hex"
        cache_weather_icon="''${cache_dir}/weather-icon"
        cache_weather_city="''${cache_dir}/weather-city"
        cache_weather_country="''${cache_dir}/weather-country"
        source /run/agenix/weather
        KEY="$WEATHER_API_KEY"
        CITY="$WEATHER_CITY"
        UNIT="imperial"
        CACHE_TTL=1800
        mkdir -p "$cache_dir"
        is_stale() {
          local file="$1"; [ ! -f "$file" ] && return 0
          local now age; now=$(date +%s); age=$(date -r "$file" +%s 2>/dev/null || echo 0)
          [ $(( now - age )) -gt "$CACHE_TTL" ]
        }
        get_weather_data() {
          local weather
          weather=$(curl -sf "http://api.openweathermap.org/data/2.5/weather?APPID=$KEY&q=$CITY&units=$UNIT" 2>/dev/null)
          if [ -n "$weather" ] && [ -n "$KEY" ]; then
            local weather_temp weather_city weather_country weather_icon_code weather_description weather_icon weather_hex
            weather_temp=$(echo "$weather"        | jq ".main.temp" | cut -d "." -f 1)
            weather_city=$(echo "$weather"        | jq -r ".name" | head -1)
            weather_country=$(echo "$weather"     | jq -r ".sys.country" | head -1)
            weather_icon_code=$(echo "$weather"   | jq -r ".weather[].icon" | head -1)
            weather_description=$(echo "$weather" | jq -r ".weather[].description" | head -1 | sed -e "s/\b\(.\)/\u\1/g")
            case "$weather_icon_code" in
              "50d"|"50n") weather_icon=""; weather_hex="#7AA2F7" ;;
              "01d")       weather_icon=""; weather_hex="#E0AF68" ;;
              "01n")       weather_icon=""; weather_hex="#BB9AF7" ;;
              "02d")       weather_icon=""; weather_hex="#A9B1D6" ;;
              "02n")       weather_icon=""; weather_hex="#A9B1D6" ;;
              "03d"|"03n") weather_icon=""; weather_hex="#A9B1D6" ;;
              "04d"|"04n") weather_icon=""; weather_hex="#A9B1D6" ;;
              "09d"|"09n") weather_icon=""; weather_hex="#7AA2F7" ;;
              "10d"|"10n") weather_icon=""; weather_hex="#7AA2F7" ;;
              "11d"|"11n") weather_icon=""; weather_hex="#E0AF68" ;;
              "13d"|"13n") weather_icon=""; weather_hex="#C0CAF5" ;;
              "40d"|"40n") weather_icon=""; weather_hex="#7DCFFF" ;;
              *)           weather_icon=""; weather_hex="#A9B1D6" ;;
            esac
            printf '%s' "$weather_icon"        > "$cache_weather_icon"
            printf '%s' "$weather_city"        > "$cache_weather_city"
            printf '%s' "$weather_country"     > "$cache_weather_country"
            printf '%s' "$weather_description" > "$cache_weather_stat"
            printf '%s' "''${weather_temp}°F"  > "$cache_weather_degree"
            printf '%s' "$weather_hex"         > "$cache_weather_hex"
          else
            [ -f "$cache_weather_stat"    ] || printf '%s' "Unavailable"  > "$cache_weather_stat"
            [ -f "$cache_weather_icon"    ] || printf '%s' "󰖐"            > "$cache_weather_icon"
            [ -f "$cache_weather_degree"  ] || printf '%s' "--°F"         > "$cache_weather_degree"
            [ -f "$cache_weather_hex"     ] || printf '%s' "#A9B1D6"      > "$cache_weather_hex"
            [ -f "$cache_weather_city"    ] || printf '%s' "South Orange" > "$cache_weather_city"
            [ -f "$cache_weather_country" ] || printf '%s' "US"           > "$cache_weather_country"
          fi
        }
        case "$1" in
          --getdata) get_weather_data ;;
          --icon)    is_stale "$cache_weather_icon"    && get_weather_data; cat "$cache_weather_icon"    2>/dev/null || printf '%s' "󰖐" ;;
          --city)    is_stale "$cache_weather_city"    && get_weather_data; cat "$cache_weather_city"    2>/dev/null || printf '%s' "South Orange" ;;
          --country) is_stale "$cache_weather_country" && get_weather_data; cat "$cache_weather_country" 2>/dev/null || printf '%s' "US" ;;
          --temp)    is_stale "$cache_weather_degree"  && get_weather_data; cat "$cache_weather_degree"  2>/dev/null || printf '%s' "--°F" ;;
          --hex)     is_stale "$cache_weather_hex"     && get_weather_data; cat "$cache_weather_hex"     2>/dev/null || printf '%s' "#A9B1D6" ;;
          --stat)    is_stale "$cache_weather_stat"    && get_weather_data; cat "$cache_weather_stat"    2>/dev/null || printf '%s' "Unavailable" ;;
        esac
      '';

      # ── Notes and scratchpad ─────────────────────────────────────────────
      eww-notes-listen = pkgs.writeShellScriptBin "eww-notes-listen" ''
        dir="$HOME/Documents/Notes"; mkdir -p "$dir"
        eww-notes-list
        ${pkgs.inotify-tools}/bin/inotifywait -q -m -e create,delete,modify,moved_to,moved_from -r "$dir" 2>/dev/null \
          | while IFS= read -r _; do sleep 0.15; eww-notes-list; done
      '';

      eww-notes-list = pkgs.writeShellScriptBin "eww-notes-list" ''
        dir="$HOME/Documents/Notes"; mkdir -p "$dir"
        esc()   { printf '%s' "$1" | tr -d '"' | tr "'" ' ' | tr -d "\\" | cut -c1-120; }
        dname() { printf '%s' "$1" | tr -d '"' | tr "'" ' ' | tr -d "\\" | tr -s ' '; }
        render_dir() {
          local rdir="$1"
          while IFS= read -r -d $'\0' f; do
            local name rname sf
            name=$(basename "$f" .md); rname=$(dname "$name"); sf=$(esc "$f")
            printf '%s' " (box :orientation \"h\" :space-evenly false :class \"note-item\" :spacing 6"
            printf '%s' "   (button :class \"note-open-btn\" :hexpand true :onclick \"eww-notes-edit '$sf'\" (label :class \"note-name\" :text \"📄 $rname\" :halign \"start\" :limit-width 26 :truncate true))"
            printf '%s' "   (button :class \"note-action-btn\" :onclick \"eww-notes-delete '$sf'\" \"x\"))"
          done < <(find "$rdir" -maxdepth 1 -name "*.md" -print0 2>/dev/null | sort -z)
          while IFS= read -r -d $'\0' d; do
            local gname sd
            gname=$(dname "$(basename "$d")"); sd=$(esc "$d")
            printf '%s' " (box :orientation \"v\" :space-evenly false :class \"note-group\" :spacing 1"
            printf '%s' "   (box :orientation \"h\" :space-evenly false :class \"note-group-header\" :spacing 4"
            printf '%s' "     (label :class \"note-group-name\" :text \"📁 $gname\" :halign \"start\" :hexpand true)"
            printf '%s' "     (button :class \"note-action-btn note-group-add\" :tooltip \"New note here\" :onclick \"eww-notes-set-target '$sd' && eww update notes-mode=note\" \"+\")"
            printf '%s' "     (button :class \"note-action-btn note-subgroup-add\" :tooltip \"New subgroup here\" :onclick \"eww-notes-set-target '$sd' && eww update notes-mode=group\" \"\")"
            printf '%s' "     (button :class \"note-action-btn\" :onclick \"eww-notes-delete-group '$sd'\" \"x\"))"
            render_dir "$d"
            printf '%s' ")"
          done < <(find "$rdir" -mindepth 1 -maxdepth 1 -type d -print0 2>/dev/null | sort -z)
        }
        printf '%s' "(box :orientation \"v\" :space-evenly false :spacing 3 :class \"notes-list\""
        count=$(find "$dir" -maxdepth 1 \( -name "*.md" -o -type d ! -path "$dir" \) 2>/dev/null | wc -l)
        if [ "$count" -eq 0 ]; then
          printf '%s' " (label :class \"notes-empty\" :text \"No notes yet\" :halign \"center\" :valign \"center\")"
        else render_dir "$dir"; fi
        printf '%s\n' ")"
      '';

      eww-notes-set-target = pkgs.writeShellScriptBin "eww-notes-set-target" ''printf '%s' "$1" > /tmp/eww-notes-target'';
      eww-notes-target-group = pkgs.writeShellScriptBin "eww-notes-target-group" ''
        printf '%s' "$1" > /tmp/eww-notes-target
        current_mode=$(eww get notes-mode 2>/dev/null | tr -d '"' | tr -d '\n')
        if [ -z "$current_mode" ]; then eww update notes-mode=note; fi
      '';
      eww-notes-new-named = pkgs.writeShellScriptBin "eww-notes-new-named" ''
        name="$1"; [ -z "$name" ] && exit 1
        dir=$(cat /tmp/eww-notes-target 2>/dev/null); [ -z "$dir" ] && dir="$HOME/Documents/Notes"
        mkdir -p "$dir"; name=$(printf '%s' "$name" | tr '/' '-')
        printf '# %s\n\n' "$name" > "$dir/$name.md"; disown
      '';
      eww-notes-new-group-named = pkgs.writeShellScriptBin "eww-notes-new-group-named" ''
        name="$1"; [ -z "$name" ] && exit 1
        name=$(printf '%s' "$name" | tr '/' '-')
        target=$(cat /tmp/eww-notes-target 2>/dev/null); [ -z "$target" ] && target="$HOME/Documents/Notes"
        mkdir -p "$target/$name"
      '';
      eww-notes-edit = pkgs.writeShellScriptBin "eww-notes-edit" ''[ -f "$1" ] || exit 1; eww close notes 2>/dev/null || true; ghostty --class=popup.term -e nvim "$1" & disown'';
      eww-notes-delete = pkgs.writeShellScriptBin "eww-notes-delete" ''rm -f  "$1"'';
      eww-notes-delete-group = pkgs.writeShellScriptBin "eww-notes-delete-group" ''rm -rf "$1"'';

      eww-scratchpad-listen = pkgs.writeShellScriptBin "eww-scratchpad-listen" ''
        [ ! -f /tmp/eww-scratchpad-idx ] && echo "1" > /tmp/eww-scratchpad-idx
        idx=$(cat /tmp/eww-scratchpad-idx)
        touch "/tmp/scratchpad-$idx.txt"
        cp "/tmp/scratchpad-$idx.txt" /tmp/eww-scratchpad-current
        cat /tmp/eww-scratchpad-current
        ${pkgs.inotify-tools}/bin/inotifywait -q -m -e moved_to /tmp 2>/dev/null \
          | while IFS= read -r line; do
              echo "$line" | grep -q "eww-scratchpad-current" && cat /tmp/eww-scratchpad-current
            done
      '';

      eww-scratchpad-goto = pkgs.writeShellScriptBin "eww-scratchpad-goto" ''
        idx="$1"; [[ "$idx" =~ ^[0-9]+$ ]] || exit 1
        [ "$idx" -lt 1 ] && idx=1
        touch "/tmp/scratchpad-$idx.txt"
        echo "$idx" > /tmp/eww-scratchpad-idx
        cp "/tmp/scratchpad-$idx.txt" /tmp/eww-scratchpad-current.tmp
        mv /tmp/eww-scratchpad-current.tmp /tmp/eww-scratchpad-current
        eww update scratchpad-idx-display="$idx" 2>/dev/null || true
      '';

      eww-scratchpad-max = pkgs.writeShellScriptBin "eww-scratchpad-max" ''
        max=1
        for f in /tmp/scratchpad-*.txt; do
          [ -f "$f" ] || continue
          n=$(basename "$f" .txt | sed 's/scratchpad-//')
          [[ "$n" =~ ^[0-9]+$ ]] || continue
          [ "$n" -gt "$max" ] && max="$n"
        done
        echo "$max"
      '';

      eww-scratchpad-prev = pkgs.writeShellScriptBin "eww-scratchpad-prev" ''
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1); max=$(eww-scratchpad-max)
        if [ "$idx" -le 1 ]; then next="$max"; else next=$((idx - 1)); fi
        eww-scratchpad-goto "$next"
      '';
      eww-scratchpad-next = pkgs.writeShellScriptBin "eww-scratchpad-next" ''
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1); max=$(eww-scratchpad-max)
        if [ "$idx" -ge "$max" ]; then next=1; else next=$((idx + 1)); fi
        eww-scratchpad-goto "$next"
      '';
      eww-scratchpad-new = pkgs.writeShellScriptBin "eww-scratchpad-new" ''
        max=$(eww-scratchpad-max); next=$((max + 1))
        touch "/tmp/scratchpad-$next.txt"
        eww-scratchpad-goto "$next"
        eww update scratchpad-idx-display="$next" 2>/dev/null || true
      '';
      eww-scratchpad-delete = pkgs.writeShellScriptBin "eww-scratchpad-delete" ''
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)
        rm -f "/tmp/scratchpad-$idx.txt"
        max=$(eww-scratchpad-max)
        if [ "$max" -eq 0 ]; then touch /tmp/scratchpad-1.txt; eww-scratchpad-goto 1
        elif [ "$idx" -gt "$max" ]; then eww-scratchpad-goto "$max"
        else eww-scratchpad-goto "$idx"; fi
      '';
      eww-scratchpad-edit = pkgs.writeShellScriptBin "eww-scratchpad-edit" ''
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)
        ghostty --class=popup.term -e nvim "/tmp/scratchpad-$idx.txt" & disown
      '';

      # ── Notification helpers ────────────────────────────
      eww-notification-popup-listen = pkgs.writeShellScriptBin "eww-notification-popup-listen" ''
        f=/tmp/eww-notification-popup; touch "$f"; sleep 0.1; cat "$f"
        ${pkgs.inotify-tools}/bin/inotifywait -q -m -e moved_to "$(dirname $f)" 2>/dev/null \
          | while IFS= read -r line; do echo "$line" | grep -q "$(basename $f)" && cat "$f"; done
      '';
      eww-notification-center-listen = pkgs.writeShellScriptBin "eww-notification-center-listen" ''
        f=/tmp/eww-notification-center; touch "$f"; sleep 0.1; cat "$f"
        ${pkgs.inotify-tools}/bin/inotifywait -q -m -e moved_to "$(dirname $f)" 2>/dev/null \
          | while IFS= read -r line; do echo "$line" | grep -q "$(basename $f)" && cat "$f"; done
      '';
      eww-notification-dismiss-id = pkgs.writeShellScriptBin "eww-notification-dismiss-id" ''
        ${pkgs.dbus}/bin/dbus-send --session --type=method_call \
          --dest=org.freedesktop.Notifications /org/freedesktop/Notifications \
          org.freedesktop.Notifications.CloseNotification uint32:"$1"
      '';
      eww-notification-dismiss-all = pkgs.writeShellScriptBin "eww-notification-dismiss-all" ''
        ${pkgs.dbus}/bin/dbus-send --session --type=method_call \
          --dest=org.freedesktop.Notifications /org/freedesktop/Notifications \
          org.freedesktop.Notifications.ClearAll
      '';
      eww-notif-mark-read = pkgs.writeShellScriptBin "eww-notif-mark-read" ''
        state=/tmp/eww-notif-state.json
        if [ -f "$state" ]; then
          total=$(${pkgs.jq}/bin/jq '.total // 0' "$state" 2>/dev/null || echo 0)
          printf '{"total":%d,"unread":0,"has_urgent":false}\n' "$total" > "$state.tmp"
          mv "$state.tmp" "$state"
        else printf '{"total":0,"unread":0,"has_urgent":false}\n' > "$state"; fi
      '';
      eww-dnd-toggle = pkgs.writeShellScriptBin "eww-dnd-toggle" ''
        dnd=/tmp/eww-dnd
        if [ -f "$dnd" ] && [ "$(cat "$dnd")" = "1" ]; then echo "0" > "$dnd"
        else echo "1" > "$dnd"; fi
      '';
      eww-notif-icon = pkgs.writeShellScriptBin "eww-notif-icon" ''
        state=/tmp/eww-notif-state.json
        if eww active-windows 2>/dev/null | grep -q '^notification-center$'; then printf '\ue7f7'; exit 0; fi
        if [ -f /tmp/eww-dnd ] && [ "$(cat /tmp/eww-dnd)" = "1" ]; then printf '\ue7f6'; exit 0; fi
        if [ ! -f "$state" ]; then printf '\ue7f4'; exit 0; fi
        unread=$(${pkgs.jq}/bin/jq '.unread // 0'        "$state" 2>/dev/null || echo 0)
        urgent=$(${pkgs.jq}/bin/jq '.has_urgent // false' "$state" 2>/dev/null || echo false)
        if [ "$unread" -gt 0 ] && [ "$urgent" = "true" ]; then printf '\ue004'
        elif [ "$unread" -gt 0 ]; then printf '\uf4fe'
        else printf '\ue7f4'; fi
      '';

      # ── Open apps and popup ──────────────────────────────────────────────
      eww-popup = pkgs.writeShellScriptBin "eww-popup" ''
        is_open() { eww active-windows 2>/dev/null | grep "$1$"; }
        start_eww() { if ! pidof eww > /dev/null; then eww daemon; sleep 1; fi; }
        bar()       { is_open "bar"       && eww close bar       || eww open bar; }
        calendar()  { is_open "calendar"  && eww close calendar  || eww open calendar; }
        dashboard() { is_open "dashboard" && eww close dashboard || eww open dashboard; }
        notification-center() {
          if is_open "notification-center"; then eww close notification-center
          else eww-notif-mark-read; eww open notification-center; fi
        }
        notes()     { is_open "notes"     && eww close notes     || eww open notes; }
        scratchpad() {
          if is_open "scratchpad"; then eww close scratchpad
          else eww-scratchpad-goto "$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)"; eww open scratchpad; fi
        }
        launcher() {
          if is_open "launcher"; then eww close launcher; return; fi
          eww-launcher-init; eww open launcher
          ( niri msg event-stream 2>/dev/null \
              | grep --line-buffered 'KeyboardFocusChanged' \
              | while IFS= read -r _; do
                  app=$(niri msg --json focused-window 2>/dev/null | jq -r '.app_id // ""')
                  if [ "$app" != "eww" ]; then
                    eww active-windows 2>/dev/null | grep -q '^launcher$' && eww close launcher
                    break
                  fi
                done ) &
        }
        start_eww
        case "$1" in
          bar)                 bar ;;
          launcher)            launcher ;;
          wifi)                ghostty --class=popup.term -e nmtui ;;
          audio)               ghostty --class=popup.term -e wiremix ;;
          calendar)            calendar ;;
          dashboard)           dashboard ;;
          notification-center) notification-center ;;
          notes)               notes ;;
          scratchpad)          scratchpad ;;
        esac
      '';

      eww-open-apps = pkgs.writeShellScriptBin "eww-open-apps" ''
        close_dashboard() { eww close dashboard 2>/dev/null || true; }
        case "$1" in
          --zen-browser) close_dashboard && zen-beta & ;;
          --whatsapp)    close_dashboard && xdg-open "https://web.whatsapp.com" & ;;
          --github)      close_dashboard && xdg-open "https://github.com" & ;;
          --codeberg)    close_dashboard && xdg-open "https://codeberg.org" & ;;
          --nvim)        close_dashboard && ghostty -e nvim & ;;
          --terminal)    close_dashboard && ghostty & ;;
          --spotify)     close_dashboard && spotify \
                           --enable-features=UseOzonePlatform,WaylandWindowDecorations \
                           --ozone-platform=wayland %U & ;;
        esac
      '';
    };
in
{
  flake.nixosModules.eww =
    { config, inputs, ... }:
    let
      username = config.my.username;
    in
    {
      age.secrets.weather = {
        file = "${inputs.secrets}/weather.age";
        owner = username;
      };
      colors.onReload = [ "eww-generate-colors" ];

      home-manager.users.${username} =
        { pkgs, ... }:
        let
          scripts = mkScripts { inherit pkgs username; };
          scriptsList = builtins.attrValues scripts;
        in
        {
          home.packages =
            with pkgs;
            [
              eww
              wiremix
              waypaper
            ]
            ++ scriptsList;

          xdg.configFile = {
            "eww/eww.yuck".text = /* yuck */ ''
              (defpoll hour               :interval "1s" "date '+%H'")
              (defpoll min  :interval "1s" "date '+%M'")
              (defpoll current-volume     :interval "1s"
                "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf \"%d\", $2 * 100}'")
              (defpoll volume-icon        :interval "1s" "eww-volume icon")
              (defpoll current-brightness :interval "2s"
                "brightnessctl -m | awk -F, '{print substr($4, 0, length($4)-1)}'")
              (defpoll brightness-icon    :interval "2s" "eww-brightness icon")
              (defpoll battery-capacity   :interval "1s" "eww-battery percent")

              (include "./bar/eww.yuck")
              (include "./dashboard/eww.yuck")
              (include "./launcher/eww.yuck")
              (include "./notifications/eww.yuck")
              (include "./notes/eww.yuck")
            '';
            "eww/eww.css".text = /* css */ ''
              @import "colors.css";
              @import "bar/eww.css";
              @import "dashboard/eww.css";
              @import "launcher/eww.css";
              @import "notifications/eww.css";
              @import "notes/eww.css";
            '';
            "eww/assets" = {
              source = ./assets;
              recursive = true;
            };
          };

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
                  local threshold="$1" lock="$lock_dir/''${threshold}"
                  mkdir -p "$lock_dir"
                  if [ ! -f "$lock" ]; then
                    touch "$lock"
                    ${pkgs.libnotify}/bin/notify-send -a "Battery" -u critical \
                      -i "battery-low" "Battery Low" "Connect Charger (''${per}%)"
                  fi
                }
                if [ "$per" -gt 20 ]; then rm -rf "$lock_dir"; exit 0; fi
                if   [ "$per" -le 5  ]; then notify_once "5"
                elif [ "$per" -le 10 ]; then notify_once "10"
                elif [ "$per" -le 20 ]; then notify_once "20"; fi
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

          systemd.user.services.eww-brightness-watcher = {
            Unit = {
              Description = "eww brightness OSD watcher";
              PartOf = [ "graphical-session.target" ];
              After = [ "graphical-session.target" ];
            };
            Service = {
              Type = "simple";
              ExecStart = pkgs.writeShellScript "eww-brightness-watcher" ''
                bright_file=$(ls /sys/class/backlight/*/brightness 2>/dev/null | head -1)
                [ -z "$bright_file" ] && exit 1
                max_file=$(ls /sys/class/backlight/*/max_brightness 2>/dev/null | head -1)
                lock=/tmp/eww-brightness-osd-open
                token_file=/tmp/eww-brightness-osd-token
                rm -f "$lock"

                ${pkgs.inotify-tools}/bin/inotifywait -q -m -e modify "$bright_file" 2>/dev/null \
                  | while IFS= read -r _; do
                      val=$(cat "$bright_file")
                      max=$(cat "$max_file")
                      pct=$(( val * 100 / max ))
                      ${pkgs.eww}/bin/eww update current-brightness="$pct"
                      ${pkgs.eww}/bin/eww update brightness-icon="$(${scripts.eww-brightness}/bin/eww-brightness icon)"
                      if [ ! -f "$lock" ]; then
                        touch "$lock"
                        ${pkgs.eww}/bin/eww open brightness-osd 2>/dev/null || true
                      fi
                      token=$RANDOM$RANDOM
                      echo "$token" > "$token_file"
                      ( my_token="$token"
                        sleep 2
                        if [ "$(cat "$token_file" 2>/dev/null)" = "$my_token" ]; then
                          ${pkgs.eww}/bin/eww close brightness-osd 2>/dev/null || true
                          rm -f "$lock"
                        fi
                      ) &
                    done
              '';
              Restart = "on-failure";
              RestartSec = "2s";
            };
            Install = {
              WantedBy = [ "graphical-session.target" ];
            };
          };

          systemd.user.services.eww-volume-watcher = {
            Unit = {
              Description = "eww volume OSD watcher";
              PartOf = [ "graphical-session.target" ];
              After = [ "graphical-session.target" ];
            };
            Service = {
              Type = "simple";
              ExecStart = pkgs.writeShellScript "eww-volume-watcher" ''
                lock=/tmp/eww-volume-osd-open
                token_file=/tmp/eww-volume-osd-token
                rm -f "$lock"
                prev_vol=""

                ${pkgs.pulseaudio}/bin/pactl subscribe 2>/dev/null \
                  | grep --line-buffered "sink" \
                  | while IFS= read -r _; do
                      vol=$(${pkgs.wireplumber}/bin/wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2 * 100}')
                      [ "$vol" = "$prev_vol" ] && continue
                      prev_vol="$vol"
                      icon=$(${scripts.eww-volume}/bin/eww-volume icon)
                      ${pkgs.eww}/bin/eww update current-volume="$vol"
                      ${pkgs.eww}/bin/eww update volume-icon="$icon"
                      if [ ! -f "$lock" ]; then
                        touch "$lock"
                        ${pkgs.eww}/bin/eww open volume-osd 2>/dev/null || true
                      fi
                      token=$RANDOM$RANDOM
                      echo "$token" > "$token_file"
                      ( my_token="$token"
                        sleep 2
                        if [ "$(cat "$token_file" 2>/dev/null)" = "$my_token" ]; then
                          ${pkgs.eww}/bin/eww close volume-osd 2>/dev/null || true
                          rm -f "$lock"
                        fi
                      ) &
                    done
              '';
              Restart = "on-failure";
              RestartSec = "2s";
            };
            Install = {
              WantedBy = [ "graphical-session.target" ];
            };
          };
        };
    };
}
