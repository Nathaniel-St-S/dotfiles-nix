{ ... }:
{
  flake.homeManagerModules.addmovies =
    { pkgs, ... }:
    let
      addmovies = pkgs.writeShellApplication {
        name = "addmovies";
        runtimeInputs = with pkgs; [
          openssh
          rsync
          findutils
          coreutils
        ];
        text = ''
          if (( $# % 2 != 0 )); then
            echo "Error: arguments must come in pairs: Movie_File YEAR"
            exit 1
          fi

          REMOTE_DIR="/srv/media/movies"
          SERVER="nathaniels@homeserver"

          while (( $# )); do
            MOVIE_PATH="$1"
            YEAR="$2"
            shift 2

            MOVIE_FILE=$(basename "$MOVIE_PATH")
            MOVIE_EXT="''${MOVIE_FILE##*.}"
            MOVIE_NAME="''${MOVIE_FILE%.*}"

            FOLDER_NAME="''${MOVIE_NAME} (''${YEAR})"

            echo "--------------------------------------------"
            echo "Processing: $FOLDER_NAME"
            echo "--------------------------------------------"

            # shellcheck disable=SC2029
            if ! ssh "$SERVER" "mkdir -p \"$REMOTE_DIR/$FOLDER_NAME\""; then
              echo "❌ ERROR: Failed to create remote directory"
              continue
            fi

            if [[ -f "$MOVIE_PATH" ]]; then
              if rsync -aPvhs \
                "$MOVIE_PATH" \
                "$SERVER:$REMOTE_DIR/$FOLDER_NAME/$FOLDER_NAME.$MOVIE_EXT"; then
                echo "✓ Movie copied (.$MOVIE_EXT)"
              else
                echo "❌ ERROR: Failed to copy movie"
                continue
              fi
            else
              echo "❌ ERROR: Movie file not found: $MOVIE_PATH"
              continue
            fi

            MOVIE_DIR=$(dirname "$MOVIE_PATH")
            SUBTITLE_COUNT=0

            while IFS= read -r -d ''' SUB_PATH; do
              if [[ -f "$SUB_PATH" ]]; then
                SUB_FILE=$(basename "$SUB_PATH")
                SUB_SUFFIX="''${SUB_FILE#"$MOVIE_NAME"}"

                TARGET_SUB="''${FOLDER_NAME}''${SUB_SUFFIX}"

                if rsync -aPvhs \
                  "$SUB_PATH" \
                  "$SERVER:$REMOTE_DIR/$FOLDER_NAME/$TARGET_SUB"; then
                  echo "✓ Subtitle copied: $SUB_FILE"
                  SUBTITLE_COUNT=$((SUBTITLE_COUNT + 1))
                else
                  echo "⚠ Subtitle copy failed: $SUB_FILE"
                fi
              fi
            done < <(find "$MOVIE_DIR" -maxdepth 1 -type f -name "''${MOVIE_NAME}*.srt" -print0)

            if (( SUBTITLE_COUNT == 0 )); then
              echo "⚠ No subtitles found"
            fi

            echo "✓ Done with $FOLDER_NAME"
          done

          echo "--------------------------------------------"
          echo "All movies processed."
          echo "--------------------------------------------"
        '';
      };
    in
    {
      home.packages = [ addmovies ];
    };
}
