{ ... }:
{
  flake.modules.homeManager.eww =
    { pkgs, ... }:
    let
      eww-notes-listen = pkgs.writeShellScriptBin "eww-notes-listen" ''
        dir="$HOME/Documents/Notes"
        mkdir -p "$dir"
        eww-notes-list
        ${pkgs.inotify-tools}/bin/inotifywait \
          -q -m -e create,delete,modify,moved_to,moved_from \
          -r "$dir" 2>/dev/null \
          | while IFS= read -r _; do
              sleep 0.15
              eww-notes-list
            done
      '';

      eww-notes-list = pkgs.writeShellScriptBin "eww-notes-list" ''
        dir="$HOME/Documents/Notes"
        mkdir -p "$dir"

        esc()   { printf '%s' "$1" | tr -d '"' | tr "'" ' ' | tr -d "\\" | cut -c1-120; }
        dname() { printf '%s' "$1" | tr -d '"' | tr "'" ' ' | tr -d "\\" | tr -s ' '; }

        render_dir() {
          local rdir="$1"

          while IFS= read -r -d $'\0' f; do
            local name rname sf
            name=$(basename "$f" .md)
            rname=$(dname "$name")
            sf=$(esc "$f")
            printf '%s' " (box :orientation \"h\" :space-evenly false :class \"note-item\" :spacing 6"
            printf '%s' "   (button :class \"note-open-btn\" :hexpand true :onclick \"eww-notes-edit '$sf'\" (label :class \"note-name\" :text \"📄 $rname\" :halign \"start\" :limit-width 26 :truncate true))"
            printf '%s' "   (button :class \"note-action-btn\" :onclick \"eww-notes-delete '$sf'\" \"x\"))"
          done < <(find "$rdir" -maxdepth 1 -name "*.md" -print0 2>/dev/null | sort -z)

          while IFS= read -r -d $'\0' d; do
            local gname sd
            gname=$(dname "$(basename "$d")")
            sd=$(esc "$d")
            printf '%s' " (box :orientation \"v\" :space-evenly false :class \"note-group\" :spacing 1"
            printf '%s' "   (box :orientation \"h\" :space-evenly false :class \"note-group-header\" :spacing 4"
            printf '%s' "     (label :class \"note-group-name\" :text \"📁 $gname\" :halign \"start\" :hexpand true)"
            printf '%s' "     (button :class \"note-action-btn note-group-add\" :tooltip \"New note here\" :onclick \"eww-notes-set-target '$sd' && eww update notes-mode=note\" \"+\")"
            printf '%s' "     (button :class \"note-action-btn note-subgroup-add\" :tooltip \"New subgroup here\" :onclick \"eww-notes-set-target '$sd' && eww update notes-mode=group\" \"\")"
            printf '%s' "     (button :class \"note-action-btn\" :onclick \"eww-notes-delete-group '$sd'\" \"x\"))"
            render_dir "$d"
            printf '%s' ")"
          done < <(find "$rdir" -mindepth 1 -maxdepth 1 -type d -print0 2>/dev/null | sort -z)
        }

        printf '%s' "(box :orientation \"v\" :space-evenly false :spacing 3 :class \"notes-list\""

        count=$(find "$dir" -maxdepth 1 \( -name "*.md" -o -type d ! -path "$dir" \) 2>/dev/null | wc -l)
        if [ "$count" -eq 0 ]; then
          printf '%s' " (label :class \"notes-empty\" :text \"No notes yet\" :halign \"center\" :valign \"center\")"
        else
          render_dir "$dir"
        fi

        printf '%s\n' ")"
      '';

      eww-notes-set-target = pkgs.writeShellScriptBin "eww-notes-set-target" ''
        printf '%s' "$1" > /tmp/eww-notes-target
      '';

      eww-notes-target-group = pkgs.writeShellScriptBin "eww-notes-target-group" ''
        printf '%s' "$1" > /tmp/eww-notes-target
        current_mode=$(eww get notes-mode 2>/dev/null | tr -d '"' | tr -d '\n')
        if [ -z "$current_mode" ]; then
          eww update notes-mode=note
        fi
      '';

      eww-notes-new-named = pkgs.writeShellScriptBin "eww-notes-new-named" ''
        name="$1"
        [ -z "$name" ] && exit 1
        dir=$(cat /tmp/eww-notes-target 2>/dev/null)
        [ -z "$dir" ] && dir="$HOME/Documents/Notes"
        mkdir -p "$dir"
        name=$(printf '%s' "$name" | tr '/' '-')
        path="$dir/$name.md"
        printf '# %s\n\n' "$name" > "$path"
        disown
      '';

      eww-notes-new-group-named = pkgs.writeShellScriptBin "eww-notes-new-group-named" ''
        name="$1"
        [ -z "$name" ] && exit 1
        name=$(printf '%s' "$name" | tr '/' '-')
        target=$(cat /tmp/eww-notes-target 2>/dev/null)
        [ -z "$target" ] && target="$HOME/Documents/Notes"
        mkdir -p "$target/$name"
      '';

      eww-notes-edit = pkgs.writeShellScriptBin "eww-notes-edit" ''
        [ -f "$1" ] || exit 1
        eww close notes 2>/dev/null || true
        ghostty --class=popup.term -e nvim "$1" &
        disown
      '';

      eww-notes-delete = pkgs.writeShellScriptBin "eww-notes-delete" ''rm -f  "$1" '';
      eww-notes-delete-group = pkgs.writeShellScriptBin "eww-notes-delete-group" ''rm -rf "$1" '';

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
        idx="$1"
        [[ "$idx" =~ ^[0-9]+$ ]] || exit 1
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
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)
        max=$(eww-scratchpad-max)
        if [ "$idx" -le 1 ]; then next="$max"; else next=$((idx - 1)); fi
        eww-scratchpad-goto "$next"
      '';

      eww-scratchpad-next = pkgs.writeShellScriptBin "eww-scratchpad-next" ''
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)
        max=$(eww-scratchpad-max)
        if [ "$idx" -ge "$max" ]; then next=1; else next=$((idx + 1)); fi
        eww-scratchpad-goto "$next"
      '';

      eww-scratchpad-new = pkgs.writeShellScriptBin "eww-scratchpad-new" ''
        max=$(eww-scratchpad-max)
        next=$((max + 1))
        touch "/tmp/scratchpad-$next.txt"
        eww-scratchpad-goto "$next"
        eww update scratchpad-idx-display="$next" 2>/dev/null || true
      '';

      eww-scratchpad-delete = pkgs.writeShellScriptBin "eww-scratchpad-delete" ''
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)
        rm -f "/tmp/scratchpad-$idx.txt"
        max=$(eww-scratchpad-max)
        if [ "$max" -eq 0 ]; then
          touch /tmp/scratchpad-1.txt
          eww-scratchpad-goto 1
        elif [ "$idx" -gt "$max" ]; then
          eww-scratchpad-goto "$max"
        else
          eww-scratchpad-goto "$idx"
        fi
      '';

      eww-scratchpad-edit = pkgs.writeShellScriptBin "eww-scratchpad-edit" ''
        idx=$(cat /tmp/eww-scratchpad-idx 2>/dev/null || echo 1)
        ghostty --class=popup.term -e nvim "/tmp/scratchpad-$idx.txt" &
        disown
      '';
    in
    {
      home.packages = [
        eww-notes-listen
        eww-notes-list
        eww-notes-set-target
        eww-notes-target-group
        eww-notes-new-named
        eww-notes-new-group-named
        eww-notes-edit
        eww-notes-delete
        eww-notes-delete-group
        eww-scratchpad-listen
        eww-scratchpad-goto
        eww-scratchpad-max
        eww-scratchpad-prev
        eww-scratchpad-next
        eww-scratchpad-new
        eww-scratchpad-delete
        eww-scratchpad-edit
      ];
    };
}
