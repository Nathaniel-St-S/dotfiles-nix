{ ... }:
{
  flake.modules.homeManager.eww =
    { pkgs, username, ... }:
    let
      music-script = pkgs.writeShellScriptBin "eww-music" ''
        Cover=/tmp/cover.png
        bkpCover="$HOME/.config/eww/assets/fallback.png"
        mpddir=~/Music

        cp "$bkpCover" /tmp/cover-default.png 2>/dev/null || true

        get_player() {
          local players
          players=$(playerctl -l 2>/dev/null)
          if echo "$players" | grep -qi "spotify"; then
            echo "$(echo "$players" | grep -i spotify | head -1)"
          elif echo "$players" | grep -qi "mpd"; then
            echo "mpd"
          else
            echo "$players" | head -1
          fi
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
            coverloc)   cp "$bkpCover" /tmp/cover-default.png
                        echo "/tmp/cover-default.png"
                        ;; 
            time)       echo "0:00" ;;
            length)     echo "0:00" ;;
            percent)    echo "0" ;;
            playlist)   echo "0/0" ;;
          esac
          exit 0
        fi

        title() {
          local t
          t=$(playerctl --player="$Control" metadata --format "{{title}}" 2>/dev/null)
          echo "''${t:-Nothing Playing}"
        }

        artist() {
          local a
          a=$(playerctl --player="$Control" metadata --format "{{artist}}" 2>/dev/null)
          echo "''${a:-Offline}"
        }

        album() {
          local a
          a=$(playerctl --player="$Control" metadata --format "{{album}}" 2>/dev/null)
          echo "''${a:-Album}"
        }

        status() {
          local s
          s=$(playerctl --player="$Control" status 2>/dev/null)
          echo "''${s:-Stopped}"
        }

        statusicon() {
          local s
          s=$(playerctl --player="$Control" status 2>/dev/null)
          case "$s" in
            Playing) echo "" ;;
            Paused)  echo "" ;;
            *)       echo "" ;;
          esac
        }

        cover() {
          local albumart trackid coverfile
          albumart=$(playerctl --player="$Control" metadata mpris:artUrl 2>/dev/null)
          trackid=$(playerctl --player="$Control" metadata mpris:trackid 2>/dev/null \
            | tr -d '/: ' | tail -c 16)
          coverfile="/tmp/cover-''${trackid:-default}.png"

          if [ -n "$albumart" ]; then
            if [ ! -s "$coverfile" ]; then
              curl -s -L \
                -A "Mozilla/5.0 (X11; Linux x86_64)" \
                "$albumart" \
                --output "$coverfile"
              [ -s "$coverfile" ] || {
                cp "$bkpCover" /tmp/cover-default.png
                coverfile="/tmp/cover-default.png"
              }
            fi
          else
            cp "$bkpCover" /tmp/cover-default.png
            coverfile="/tmp/cover-default.png"
          fi
          echo "$coverfile"
        }

        ctime() {
          local t
          t=$(playerctl --player="$Control" position \
            --format "{{ duration(position) }}" 2>/dev/null)
          echo "''${t:-0:00}"
        }

        clength() {
          local l
          l=$(playerctl --player="$Control" metadata \
            --format "{{ duration(mpris:length) }}" 2>/dev/null)
          echo "''${l:-0:00}"
        }

        percent() {
          local pos len pct
          pos=$(playerctl --player="$Control" position 2>/dev/null)
          len=$(playerctl --player="$Control" metadata mpris:length 2>/dev/null)
          if [ -n "$pos" ] && [ -n "$len" ] && [ "$len" != "0" ]; then
            pct=$(awk "BEGIN {printf \"%.0f\", ($pos / ($len / 1000000)) * 100}")
            echo $(( pct > 100 ? 100 : pct < 0 ? 0 : pct ))
          else
            echo "0"
          fi
        }

        playlist() {
          local n
          n=$(playerctl --player="$Control" metadata xesam:trackNumber 2>/dev/null)
          echo "''${n:-0}"
        }

        mpccover() {
          ffmpeg -i "$mpddir/$(mpc current -f %file%)" "''${Cover}" -y 2>/dev/null \
            || cp "$bkpCover" "$Cover"
          echo "$Cover"
        }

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
          coverloc)
            if echo "$Control" | grep -qi "mpd"; then
              mpccover
            else
              cover
            fi
            ;;
          showcover)  cover | xargs feh ;;
          time)       ctime ;;
          length)     clength ;;
          percent)    percent ;;
          playlist)   playlist ;;
          *)
            echo "Usage: eww-music [next|previous|toggle|title|artist|album|status|statusicon|coverloc|time|length|percent|playlist]"
            ;;
        esac 2>/dev/null
      '';

      song-duration-script = pkgs.writeShellScriptBin "eww-song-duration" ''

        players=$(playerctl -l 2>/dev/null)

        if [ -z "$players" ]; then
          mpc status 2>/dev/null | grep "%)" \
            | awk '{ print $4 }' \
            | awk -F% '{ print $1 }' \
            | awk 'sub(/^.{1}/,"")' \
            || echo "0"
          exit 0
        fi

        if echo "$players" | grep -qi "spotify"; then
          Control=$(echo "$players" | grep -i spotify | head -1)
        elif echo "$players" | grep -qi "mpd"; then
          Control="mpd"
        else
          Control=$(echo "$players" | head -1)
        fi

        pos=$(playerctl --player="$Control" position 2>/dev/null)
        len=$(playerctl --player="$Control" metadata mpris:length 2>/dev/null)

        if [ -n "$pos" ] && [ -n "$len" ] && [ "$len" != "0" ]; then
          awk "BEGIN {
            pct = ($pos / ($len / 1000000)) * 100
            if (pct > 100) pct = 100
            if (pct < 0)   pct = 0
            printf \"%.0f\", pct
          }"
        else
          echo "0"
        fi
      '';

      pfp-icon = pkgs.writeShellScriptBin "eww-pfp" ''
        dir="$HOME/.config/eww/assets"
        bkpProfile="$dir/fallback-profile.png"

        profile=$(find "$dir" -maxdepth 1 -regextype posix-extended \
          -regex ".*/${username}-profile\.(png|jpg|jpeg|webp)" | head -1)

        if [ -z "$profile" ]; then
          echo "$bkpProfile"
        else
          echo "$profile"
        fi
      '';

      quotes-json = pkgs.writeText "eww-quotes.json" (builtins.readFile ../assets/quotes.json);

      quotes-script = pkgs.writeShellScriptBin "eww-quotes" ''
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

        if [ ! -f "$CACHE_QUOTE" ] || [ ! -s "$CACHE_QUOTE" ]; then
          pick_quote
        fi

        case "$1" in
          quote)
            pick_quote
            cat "$CACHE_QUOTE"
            ;;
          author)
            [ ! -f "$CACHE_AUTHOR" ] && pick_quote
            echo "~ $(cat "$CACHE_AUTHOR") ~"
            ;;
          update)
            pick_quote
            ;;
        esac
      '';

      sys-info = pkgs.writeShellScriptBin "eww-sys-info" ''
        PREV_TOTAL=0
        PREV_IDLE=0
        cpuFile="/tmp/.cpu_usage"

        get_cpu() {
          if [[ -f "''${cpuFile}" ]]; then
            fileCont=$(cat "''${cpuFile}")
            PREV_TOTAL=$(echo "''${fileCont}" | head -n 1)
            PREV_IDLE=$(echo "''${fileCont}" | tail -n 1)
          fi

          CPU=(`cat /proc/stat | grep '^cpu '`)
          unset CPU[0]
          IDLE=''${CPU[4]}

          TOTAL=0

          for VALUE in "''${CPU[@]:0:4}"; do
            let "TOTAL=$TOTAL+$VALUE"
          done

          if [[ "''${PREV_TOTAL}" != "" ]] && [[ "''${PREV_IDLE}" != "" ]]; then
            let "DIFF_IDLE=$IDLE-$PREV_IDLE"
            let "DIFF_TOTAL=$TOTAL-$PREV_TOTAL"
            let "DIFF_USAGE=(1000*($DIFF_TOTAL-$DIFF_IDLE)/$DIFF_TOTAL+5)/10"
            echo "''${DIFF_USAGE}"
          else
            echo "?"
          fi

          echo "''${TOTAL}" > "''${cpuFile}"
          echo "''${IDLE}" >> "''${cpuFile}"
        }

        get_mem() {
          printf "%.0f\n" $(free -m | grep Mem | awk '{print ($3/$2)*100}')
        }

        get_bat(){
          BAT=`ls /sys/class/power_supply | grep BAT | head -n 1`
          cat /sys/class/power_supply/''${BAT}/capacity
        }

        get_bright(){
          brightnessctl -m -d amdgpu_bl0 | awk -F, '{print substr($4, 0, length($4)-1)}' | tr -d '%'
        }

        get_vol(){
          amixer -D pulse sget Master | grep 'Left:' | awk -F'[][]' '{ print $2 }' | tr -d '%'
        }

        if [[ "$1" == "--cpu" ]]; then
          get_cpu
        elif [[ "$1" == "--mem" ]]; then
          get_mem
        elif [[ "$1" == "--bat" ]]; then
          get_bat
        elif [[ "$1" == "--bri" ]]; then
          get_bright
        elif [[ "$1" == "--vol" ]]; then
          get_vol
        fi
      '';

      task-script = pkgs.writeShellScriptBin "eww-task" ''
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
            percent_used="$(df -h / | tail -n -1 | awk '{ print $4 "\t" }')"
            df -h / | tail -n -1 | awk '{ print $3" / "$4 }'
            ;;
          mem)
            while IFS=":" read -r a b; do
                  case $a in
                    "MemTotal") ((mem_used+=''${b/kB})); mem_total="''${b/kB}" ;;
                    "Shmem") ((mem_used+=''${b/kB}))  ;;
                    "MemFree" | "Buffers" | "Cached" | "SReclaimable")
                    mem_used="$((mem_used-=''${b/kB}))"
                  ;;
                  esac
            done < /proc/meminfo

                echo "$((mem_used / 1024))kb / $((mem_total / 1024))kb"
            ;;
        esac
      '';

      todo-script = pkgs.writeShellScriptBin "eww-todo" ''
        todo="$(todo.sh list | head -n -2 | sed -e '/[0-9]\+[[:blank:]]x/d' -e 's/\x1B\[[0-9;]*[JKmsu]//g;/. x 2/d')"
        aprinum=$(echo "$todo" | grep "^[[:digit:]]*[[:blank:]](A).*$" | wc -l)
        otherprinum=$(echo "$todo" | grep -v "^[[:digit:]]*[[:blank:]](A).*$" | wc -l)

        case $1 in
          apri)
            echo "$todo" | grep "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g';;
          aprinum)
            echo $aprinum ;;
          otherpri)
            echo "$todo" | grep -v "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g' ;;
          otherprinum)
            echo $otherprinum ;;
          adaptive)
            if [ "$aprinum" -gt 0 ]; then
              echo "$todo" | grep "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g'
            elif [ "$otherprinum" -gt 0 ]; then
              echo "$todo" | grep -v "^[[:digit:]]*[[:blank:]](A).*$" | sed 's/. (.) //g'
            else
              echo ""
            fi
            ;;
          adaptivenum)
            if [ "$aprinum" -gt 0 ]; then
              echo $aprinum
            elif [ "$otherprinum" -gt 0 ]; then
              echo $otherprinum
            else
              echo "0"
            fi
            ;;
          totnum)
            echo "$todo" | wc -l ;;
          appoint)
            base="$(calcurse -n | tail -n +2)"
            base="''${base#"''${base%%[![:space:]]*}"}"
            echo "''${base##*] }"
            ;;
          appoint-time)
            base="$(calcurse -n | tail -n +2)"
            time_left="''${base#*[}"
            echo "''${time_left%]*}" | sed -E 's/([[:digit:]]+):0?([[:digit:]]+)/\1h \2min/'
            ;;
        esac
      '';

      weather-script = pkgs.writeShellScriptBin "eww-weather" ''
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
          local file="$1"
          [ ! -f "$file" ] && return 0
          local now age
          now=$(date +%s)
          age=$(date -r "$file" +%s 2>/dev/null || echo 0)
          [ $(( now - age )) -gt "$CACHE_TTL" ]
        }

        get_weather_data() {
          local weather
          weather=$(curl -sf \
            "http://api.openweathermap.org/data/2.5/weather?APPID=$KEY&q=$CITY&units=$UNIT")

          if [ -n "$weather" ]; then
            local weather_temp weather_city weather_country
            local weather_icon_code weather_description
            local weather_icon weather_hex

            weather_temp=$(echo "$weather"        | jq ".main.temp" | cut -d "." -f 1)
            weather_city=$(echo "$weather"        | jq -r ".name" | head -1)
            weather_country=$(echo "$weather"     | jq -r ".sys.country" | head -1)
            weather_icon_code=$(echo "$weather"   | jq -r ".weather[].icon" | head -1)
            weather_description=$(echo "$weather" | jq -r ".weather[].description" \
              | head -1 | sed -e "s/\b\(.\)/\u\1/g")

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
          --getdata)
            get_weather_data
            ;;
          --icon)
            is_stale "$cache_weather_icon" && get_weather_data
            cat "$cache_weather_icon"    2>/dev/null || printf '%s' "󰖐"
            ;;
          --city)
            is_stale "$cache_weather_city" && get_weather_data
            cat "$cache_weather_city"    2>/dev/null || printf '%s' "South Orange"
            ;;
          --country)
            is_stale "$cache_weather_country" && get_weather_data
            cat "$cache_weather_country" 2>/dev/null || printf '%s' "US"
            ;;
          --temp)
            is_stale "$cache_weather_degree" && get_weather_data
            cat "$cache_weather_degree"  2>/dev/null || printf '%s' "--°F"
            ;;
          --hex)
            is_stale "$cache_weather_hex" && get_weather_data
            cat "$cache_weather_hex"     2>/dev/null || printf '%s' "#A9B1D6"
            ;;
          --stat)
            is_stale "$cache_weather_stat" && get_weather_data
            cat "$cache_weather_stat"    2>/dev/null || printf '%s' "Unavailable"
            ;;
        esac
      '';
    in
    {
      home.packages = with pkgs; [
        music-script
        song-duration-script
        quotes-script
        sys-info
        procps
        task-script
        calcurse
        todo-script
        weather-script
        pfp-icon
      ];
    };
}
