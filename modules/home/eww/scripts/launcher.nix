{ ... }:
{
  flake.modules.homeManager.eww =
    { pkgs, ... }:
    let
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
          printf '%s\n' \
            '(label :class "launcher-empty" :text "No results" :halign "center")' \
            > "$out"
          : > /tmp/eww-launcher-first
          exit 0
        fi

        printf "%s\n" "$results" | head -1 | cut -f2 > /tmp/eww-launcher-first

        buf='(box :orientation "v" :space-evenly false :spacing 2'
        while IFS=$'\t' read -r name desktop; do
          [ -z "$name" ] && continue
          safe=$(printf '%s' "$name" | tr -d '\n\r' \
                   | sed 's/\\/\\\\/g; s/"/\\"/g')
          buf="$buf (button :class \"launcher-app\" \
                             :onclick \"eww-launch-app $desktop\" \
                   (label :class \"launcher-app-name\" \
                          :halign \"start\" \
                          :limit-width 48 \
                          :text \"$safe\"))"
        done <<< "$results"
        buf="$buf)"

        printf '%s\n' "$buf" > "$out"
      '';

      eww-launcher-accept = pkgs.writeShellScriptBin "eww-launcher-accept" ''
        query=$(cat /tmp/eww-launcher-query 2>/dev/null | tr -d '[:space:]')
        if [ -z "$query" ]; then
          eww close launcher
          exit 0
        fi
        first=$(cat /tmp/eww-launcher-first 2>/dev/null | tr -d '[:space:]')
        [ -z "$first" ] && exit 0
        eww-launch-app "$first"
      '';

      eww-launcher-listen = pkgs.writeShellScriptBin "eww-launcher-listen" ''
        out=/tmp/eww-launcher-apps
        touch "$out"
        cat "$out"
        inotifywait -q -m -e close_write "$out" 2>/dev/null | while IFS= read -r _; do
          cat "$out"
        done
      '';

      eww-launch-app = pkgs.writeShellScriptBin "eww-launch-app" ''
        desktop="$1"
        eww close launcher 2>/dev/null || true

        IFS=: read -ra xdg_dirs <<< "''${XDG_DATA_DIRS}:''${HOME}/.local/share"
        for base in "''${xdg_dirs[@]}"; do
          f="$base/applications/$desktop.desktop"
          [ -f "$f" ] || continue
          exec_line=$(grep -m1 '^Exec='     "$f" | cut -d= -f2- \
                        | sed 's/ *%[a-zA-Z]//g')
          terminal=$(grep  -m1 '^Terminal=' "$f" | cut -d= -f2-)
          if [ "$terminal" = "true" ]; then
            nohup ghostty -e sh -c "$exec_line" >/dev/null 2>&1 &
          else
            nohup sh -c "$exec_line" >/dev/null 2>&1 &
          fi
          disown
          break
        done
      '';
    in
    {
      home.packages = with pkgs; [
        fzf
        inotify-tools
        eww-launcher-init
        eww-launcher-search
        eww-launcher-accept
        eww-launcher-listen
        eww-launch-app
      ];
    };
}
