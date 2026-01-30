{ ... }:
{
  flake.modules.homeManager.theme-scripts =
    { inputs, pkgs, ... }:
    let
      generate-colors = pkgs.writeShellApplication {
        name = "generate-colors";
        runtimeInputs = with pkgs; [
          coreutils
          swww
          pywal
        ];
        text = /* bash */ ''
          log=/tmp/waypaper-post.log
          exec >> "$log" 2>&1
          echo "POST-COMMAND CALLED at $(date)"
          echo "Argument received: ''${1:-}'"

          # Waypaper doesn't reliably pass the wallpaper as $1 — read from config.
          WALLPAPER=$(grep "^wallpaper = " "''${XDG_CONFIG_HOME:-$HOME/.config}/waypaper/config.ini" | cut -d' ' -f3)
          WALLPAPER="''${WALLPAPER/#\~/$HOME}"
          echo "Using wallpaper from config: $WALLPAPER"

          if [ ! -f "$WALLPAPER" ]; then
            echo "ERROR: Wallpaper file not found: $WALLPAPER"
            exit 1
          fi

          # ── Pywal ────────────────────────────────────────────────────────────────
          echo "Running pywal..."
          wal -i "$WALLPAPER" -n -q
          ln -sf "$(cat "''${XDG_CACHE_HOME:-$HOME/.cache}/wal/wal")" "''${XDG_CACHE_HOME:-$HOME/.cache}/current-wallpaper"

          echo "Reloading niri colors..."
          niri-generate-colors

          echo "Generating eww colors..."
          eww-generate-colors

          if pgrep eww > /dev/null; then
            echo "Reloading eww styles..."
            eww reload
          fi

          echo "POST-COMMAND FINISHED at $(date)"
          echo "---"
        '';
      };

      backgroundsPath = "${inputs.backgrounds}";
      random-wallpaper = pkgs.writeShellApplication {
        name = "random-wallpaper";
        runtimeInputs = with pkgs; [
          coreutils
          swww
          pywal
          generate-colors
        ];
        text = /* bash */ ''
          log=/tmp/random-wallpaper.log
          exec >> "$log" 2>&1
          echo "random-wallpaper called at $(date)"

          WALLPAPER=$(find "${backgroundsPath}" -type f \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" \) | shuf -n1)

          if [ -z "$WALLPAPER" ]; then
            echo "ERROR: no wallpaper found in ${backgroundsPath}"
            exit 1
          fi

          echo "Selected: $WALLPAPER"

          # Update waypaper config so generate-colors picks it up
          CONFIG="''${XDG_CONFIG_HOME:-$HOME/.config}/waypaper/config.ini"
          mkdir -p "$(dirname "$CONFIG")"
          if [ -f "$CONFIG" ]; then
            sed -i "s|^wallpaper = .*|wallpaper = $WALLPAPER|" "$CONFIG"
          else
            printf '[Settings]\nwallpaper = %s\n' "$WALLPAPER" > "$CONFIG"
          fi

          # Set the wallpaper
          swww img "$WALLPAPER" --transition-type fade --transition-duration 1

          # Regenerate the colorscheme and reload everything
          generate-colors

          echo "random-wallpaper finished at $(date)"
          echo "---"
        '';
      };
    in
    {
      home.packages = with pkgs; [
        waypaper
        generate-colors
        random-wallpaper
      ];
    };
}
