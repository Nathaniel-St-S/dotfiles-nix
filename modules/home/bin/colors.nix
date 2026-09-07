_: {
  flake.modules.colors.home =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      backgroundsPath = "${config.home.homeDirectory}/Pictures/Wallpapers";
      reloadCommands = lib.concatStringsSep "\n" config.colors.onReload;

      generate-colors = pkgs.writeShellApplication {
        name = "generate-colors";
        runtimeInputs = with pkgs; [
          coreutils
          awww
          pywal
        ];
        text = /* bash */ ''
          log=/tmp/waypaper-post.log
          exec >> "$log" 2>&1
          echo "POST-COMMAND CALLED at $(date)"
          echo "Argument received: ''${1:-}"

          WALLPAPER=$(grep "^wallpaper = " "''${XDG_CONFIG_HOME:-$HOME/.config}/waypaper/config.ini" | cut -d' ' -f3)
          WALLPAPER="''${WALLPAPER/#\~/$HOME}"
          echo "Using wallpaper from config: $WALLPAPER"

          if [ ! -f "$WALLPAPER" ]; then
            echo "ERROR: Wallpaper file not found: $WALLPAPER"
            exit 1
          fi

          echo "Running pywal..."
          wal -i "$WALLPAPER" -n -q
          ln -sf "$(cat "''${XDG_CACHE_HOME:-$HOME/.cache}/wal/wal")" \
                 "''${XDG_CACHE_HOME:-$HOME/.cache}/current-wallpaper"

          ${reloadCommands}

          if pgrep eww > /dev/null; then
            echo "Reloading eww styles..."
            eww reload
          fi

          swaync-client --reload-config
          swaync-client --reload-css

          echo "POST-COMMAND FINISHED at $(date)"
          echo "---"
        '';
      };

      random-wallpaper = pkgs.writeShellApplication {
        name = "random-wallpaper";
        runtimeInputs = with pkgs; [
          coreutils
          awww
          pywal
          generate-colors
        ];
        text = /* bash */ ''
          log=/tmp/random-wallpaper.log
          exec >> "$log" 2>&1
          echo "random-wallpaper called at $(date)"

          WALLPAPER=$(find "${backgroundsPath}" -type f \
            \( -name "*.jpg" -o -name "*.jpeg" -o -name "*.png" \) | shuf -n1)

          if [ -z "$WALLPAPER" ]; then
            echo "ERROR: no wallpaper found in ${backgroundsPath}"
            exit 1
          fi

          echo "Selected: $WALLPAPER"

          CONFIG="''${XDG_CONFIG_HOME:-$HOME/.config}/waypaper/config.ini"
          mkdir -p "$(dirname "$CONFIG")"
          if [ -f "$CONFIG" ]; then
            sed -i "s|^wallpaper = .*|wallpaper = $WALLPAPER|" "$CONFIG"
          else
            printf '[Settings]\nwallpaper = %s\n' "$WALLPAPER" > "$CONFIG"
          fi

          awww img "$WALLPAPER" --transition-type fade --transition-duration 1
          generate-colors

          echo "random-wallpaper finished at $(date)"
          echo "---"
        '';
      };
    in
    {
      home.packages = with pkgs; [
        awww
        waypaper
        generate-colors
        random-wallpaper
      ];

      my.persistence.directories = [
        ".config/waypaper"
        ".cache/waypaper"
        ".cache/wal"
        ".cache/awww"
      ];
    };
}
