{ ... }:
{
  flake.nixosModules.addbooks =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      my.allowedUnfreePackages = [ "unrar" ];

      home-manager.users.${username} =
        { pkgs, ... }:
        let
          addbooks = pkgs.writeShellApplication {
            name = "addbooks";
            runtimeInputs = with pkgs; [
              openssh
              rsync
              unzip
              unrar
            ];
            text = ''
              REMOTE_BOOKS_DIR="/srv/media/books"
              REMOTE_COMICS_DIR="/srv/media/comics"
              SERVER="nathaniels@homeserver"

              show_usage() {
                echo "Usage:"
                echo "  Books:   $0 --book \"Author Name\" \"Book Title\" file.epub [\"Author\" \"Title\" file.pdf ...]"
                echo "  Comics:  $0 --comic \"Series Name\" \"Volume 01\" chapter.cbz [\"Series\" \"Volume\" chapter.cbr ...]"
                echo ""
                echo "Supported book formats: .epub, .pdf, .mobi, .azw3"
                echo "Supported comic formats: .cbz, .cbr, image folders"
                echo ""
                echo "Examples:"
                echo "  $0 --book \"Brandon Sanderson\" \"The Way of Kings\" way_of_kings.epub"
                echo "  $0 --comic \"One Piece\" \"Volume 01\" chapter_001.cbz chapter_002.cbr"
                echo "  $0 --comic \"Manga Series\" \"Volume 01\" \"Chapter 001/\" \"Chapter 002/\""
                exit 1
              }

              is_directory() {
                [[ -d "$1" ]]
              }

              get_extension() {
                local path="$1"
                if is_directory "$path"; then
                  echo ""
                else
                  echo "''${path##*.}"
                fi
              }

              is_properly_numbered() {
                local filename="$1"
                if [[ "$filename" =~ ^([Cc]hapter[[:space:]]?|[Cc]h\.?[[:space:]]?)?[0-9]{3,}(\.|$) ]]; then
                  return 0
                fi
                return 1
              }

              get_comic_metadata_number() {
                local filepath="$1"
                local ext meta
                ext=$(get_extension "$filepath")

                if [[ "$ext" == "cbz" ]]; then
                  meta=$(unzip -p "$filepath" ComicInfo.xml 2>/dev/null \
                    | grep -oP '(?<=<Number>)[^<]+' | head -1) || true
                  if [[ "$meta" =~ ^[0-9]+$ ]]; then
                    printf "%03d" "$meta"
                    return 0
                  fi
                fi

                if [[ "$ext" == "cbr" ]]; then
                  meta=$(unrar p -inul "$filepath" ComicInfo.xml 2>/dev/null \
                    | grep -oP '(?<=<Number>)[^<]+' | head -1) || true
                  if [[ "$meta" =~ ^[0-9]+$ ]]; then
                    printf "%03d" "$meta"
                    return 0
                  fi
                fi

                echo ""
              }

              get_epub_title() {
                local filepath="$1"
                local ext title
                ext=$(get_extension "$filepath")

                if [[ "$ext" == "epub" ]]; then
                  title=$(unzip -p "$filepath" "*.opf" 2>/dev/null \
                    | grep -oP '(?<=<dc:title>)[^<]+' | head -1) || true
                  if [[ -n "$title" ]]; then
                    echo "$title"
                    return 0
                  fi
                fi

                echo ""
              }

              get_epub_author() {
                local filepath="$1"
                local ext author
                ext=$(get_extension "$filepath")

                if [[ "$ext" == "epub" ]]; then
                  author=$(unzip -p "$filepath" "*.opf" 2>/dev/null \
                    | grep -oP '(?<=<dc:creator>)[^<]+' | head -1) || true
                  if [[ -n "$author" ]]; then
                    echo "$author"
                    return 0
                  fi
                fi

                echo ""
              }

              determine_comic_filename() {
                local filepath="$1"
                local fallback_number="$2"
                local filename
                filename=$(basename "$filepath")

                if is_directory "$filepath"; then
                  local dirname
                  dirname=$(basename "$filepath")

                  if is_properly_numbered "$dirname"; then
                    local num
                    num=$(echo "$dirname" | grep -oP '[0-9]{3,}' | head -1)
                    if [[ -n "$num" ]]; then
                      printf "Chapter %03d" "$((10#$num))"
                      return 0
                    fi
                    echo "$dirname"
                    return 0
                  fi

                  echo "Chapter ''${fallback_number}"
                  return 0
                fi

                local extension basename_no_ext
                extension=$(get_extension "$filepath")
                basename_no_ext="''${filename%.*}"

                if is_properly_numbered "$filename"; then
                  local num
                  num=$(echo "$basename_no_ext" | grep -oP '[0-9]{3,}' | head -1)
                  if [[ -n "$num" ]]; then
                    printf "Chapter %03d.%s" "$((10#$num))" "$extension"
                    return 0
                  fi
                  echo "$filename"
                  return 0
                fi

                local chapter_num
                chapter_num=$(get_comic_metadata_number "$filepath")

                if [[ -n "$chapter_num" ]]; then
                  echo "Chapter ''${chapter_num}.''${extension}"
                  return 0
                fi

                echo "Chapter ''${fallback_number}.''${extension}"
              }

              if (( $# < 3 )); then
                show_usage
              fi

              MODE="$1"
              shift

              case "$MODE" in
                --book)
                  if (( $# < 3 )); then
                    echo "Error: --book requires at least Author, Title, and one file"
                    show_usage
                  fi

                  echo "============================================"
                  echo "Adding Books"
                  echo "============================================"
                  echo ""

                  SUCCESS=0
                  FAILED=0

                  while (( $# >= 3 )); do
                    AUTHOR="$1"
                    TITLE="$2"
                    FILE_PATH="$3"
                    shift 3

                    if [[ ! -f "$FILE_PATH" ]]; then
                      echo "❌ File not found: $FILE_PATH"
                      FAILED=$((FAILED + 1))
                      echo ""
                      continue
                    fi

                    FILE_EXT=$(get_extension "$FILE_PATH")

                    META_TITLE=$(get_epub_title "$FILE_PATH")
                    META_AUTHOR=$(get_epub_author "$FILE_PATH")

                    FINAL_TITLE="''${META_TITLE:-$TITLE}"
                    FINAL_AUTHOR="''${META_AUTHOR:-$AUTHOR}"

                    TARGET_DIR="$REMOTE_BOOKS_DIR/$FINAL_AUTHOR/$FINAL_TITLE"

                    echo "Book: $FINAL_TITLE"
                    if [[ -n "$META_TITLE" && "$META_TITLE" != "$TITLE" ]]; then
                      echo "  (metadata title: $META_TITLE)"
                    fi
                    echo "Author: $FINAL_AUTHOR"
                    if [[ -n "$META_AUTHOR" && "$META_AUTHOR" != "$AUTHOR" ]]; then
                      echo "  (metadata author: $META_AUTHOR)"
                    fi
                    echo "Format: .$FILE_EXT"
                    echo "File: $(basename "$FILE_PATH")"

                    printf -v SAFE_DIR "%q" "$TARGET_DIR"
                    if ! ssh "$SERVER" mkdir -p "$SAFE_DIR"; then
                      echo "❌ ERROR: Failed to create remote directory: $TARGET_DIR"
                      FAILED=$((FAILED + 1))
                      echo ""
                      continue
                    fi

                    if rsync -aPvhs "$FILE_PATH" "$SERVER:$TARGET_DIR/$FINAL_TITLE.$FILE_EXT"; then
                      echo "✓ Success"
                      SUCCESS=$((SUCCESS + 1))
                    else
                      echo "❌ Failed to copy"
                      FAILED=$((FAILED + 1))
                    fi
                    echo ""
                  done

                  echo "============================================"
                  echo "Summary:"
                  echo "  ✓ Successful: $SUCCESS"
                  if (( FAILED > 0 )); then
                    echo "  ❌ Failed: $FAILED"
                  fi
                  echo "============================================"
                  ;;

                --comic)
                  if (( $# < 3 )); then
                    echo "Error: --comic requires Series, Volume, and at least one file"
                    show_usage
                  fi

                  SERIES="$1"
                  VOLUME="$2"
                  shift 2

                  if [[ $# -eq 0 ]]; then
                    echo "Error: --comic requires at least one file"
                    show_usage
                  fi

                  TARGET_DIR="$REMOTE_COMICS_DIR/$SERIES/$VOLUME"

                  echo "============================================"
                  echo "Adding Comics"
                  echo "Series: $SERIES"
                  echo "Volume: $VOLUME"
                  echo "Files: $#"
                  echo "============================================"
                  echo ""

                  printf -v SAFE_DIR "%q" "$TARGET_DIR"
                  if ! ssh "$SERVER" mkdir -p "$SAFE_DIR"; then
                    echo "❌ ERROR: Failed to create remote directory: $TARGET_DIR"
                    exit 1
                  fi

                  echo "✓ Remote directory ready"
                  echo ""

                  FILE_MAPPINGS=()
                  FALLBACK_NUM=1

                  for FILE_PATH in "$@"; do
                    if [[ ! -f "$FILE_PATH" && ! -d "$FILE_PATH" ]]; then
                      echo "❌ File/folder not found: $FILE_PATH"
                      continue
                    fi

                    FALLBACK_NUMBER=$(printf "%03d" "$FALLBACK_NUM")
                    NEW_NAME=$(determine_comic_filename "$FILE_PATH" "$FALLBACK_NUMBER")

                    FILE_MAPPINGS+=("$FILE_PATH|$NEW_NAME")
                    FALLBACK_NUM=$((FALLBACK_NUM + 1))
                  done

                  mapfile -t FILE_MAPPINGS < <(printf '%s\n' "''${FILE_MAPPINGS[@]}" | sort -t'|' -k2)

                  SUCCESS=0
                  FAILED=0

                  for MAPPING in "''${FILE_MAPPINGS[@]}"; do
                    FILE_PATH="''${MAPPING%%|*}"
                    NEW_NAME="''${MAPPING##*|}"
                    ORIGINAL_NAME=$(basename "$FILE_PATH")

                    if is_directory "$FILE_PATH"; then
                      if [[ "$ORIGINAL_NAME" != "$NEW_NAME" ]]; then
                        echo "Copying folder: $ORIGINAL_NAME"
                        echo "             → $NEW_NAME"
                      else
                        echo "Copying folder: $NEW_NAME"
                      fi

                      if rsync -aPvhs "$FILE_PATH/" "$SERVER:$TARGET_DIR/$NEW_NAME/"; then
                        echo "✓ Success"
                        SUCCESS=$((SUCCESS + 1))
                      else
                        echo "❌ Failed"
                        FAILED=$((FAILED + 1))
                      fi
                    else
                      if [[ "$ORIGINAL_NAME" != "$NEW_NAME" ]]; then
                        echo "Copying: $ORIGINAL_NAME"
                        echo "      → $NEW_NAME"
                      else
                        echo "Copying: $NEW_NAME"
                      fi

                      if rsync -aPvhs "$FILE_PATH" "$SERVER:$TARGET_DIR/$NEW_NAME"; then
                        echo "✓ Success"
                        SUCCESS=$((SUCCESS + 1))
                      else
                        echo "❌ Failed"
                        FAILED=$((FAILED + 1))
                      fi
                    fi
                    echo ""
                  done

                  echo "============================================"
                  echo "Summary:"
                  echo "  ✓ Successful: $SUCCESS"
                  if (( FAILED > 0 )); then
                    echo "  ❌ Failed: $FAILED"
                  fi
                  echo "  Target: $TARGET_DIR"
                  echo "============================================"
                  ;;

                *)
                  echo "Error: Unknown mode '$MODE'"
                  show_usage
                  ;;
              esac
            '';
          };
        in
        {
          home.packages = [ addbooks ];
        };
    };
}
