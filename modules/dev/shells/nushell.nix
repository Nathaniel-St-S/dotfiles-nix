{
  local.modules.nushell.home =
    { config, ... }:
    let
      cacheDir = config.xdg.cacheHome;
    in
    {
      programs.nushell = {
        enable = true;
        # At long last, i can use my home-manager settings
        loadSessionVariables = true;

        shellAliases = {
          wget = ''wget -c --hsts-file=($env.XDG_DATA_HOME | path join "wget-hsts")'';
          mkdir = "mkdir -v";

          rm = "rm -I -v";

          ls = "ls -as";
          lk = "ls -asd";
          lr = "ls -a **/*";
          lls = "ls -la";

          gd = ''git diff --output-indicator-new=" " --output-indicator-old=" "'';
          gl = ''^git log --graph --date=format:"%d/%m/%y" --pretty=format:"%C(yellow)%h%Creset %C(white)%ad%Creset %C(bold)%s %C(bold green)%D%Creset%n"'';
        };

        extraConfig = /* nu */ ''
          $env.config = {
            show_banner: false

            completions: {
              case_sensitive: false
              quick:          true
              partial:        true
              algorithm:      "fuzzy"
            }

            history: {
              max_size:     100_000
              sync_on_enter: true
              file_format:  "sqlite"
              isolation:    false
            }

            cursor_shape: {
              vi_insert: line
              vi_normal: block
              emacs: line
            }

            color_config: {
              separator:                   white
              leading_trailing_space_bg:   { attr: n }
              header:                      green_bold
              empty:                       blue
              bool:                        white
              int:                         white
              filesize:                    cyan
              duration:                    white
              date:                        purple
              range:                       white
              float:                       white
              string:                      white
              nothing:                     white
              binary:                      white
              cellpath:                    white
              row_index:                   green_bold
              record:                      white
              list:                        white
              block:                       white
              hints:                       dark_gray
            }

            hooks: {
              pre_prompt: [{||
                if ("${cacheDir}/noctalia/ls_colors" | path exists) {
                  $env.LS_COLORS = (open --raw "${cacheDir}/noctalia/ls_colors" | str trim)
                }
              }]
            }

            buffer_editor: "nvim"
          }

          def lf [] {
            ls | where type == file
          }

          def ldir [] {
            ls | where type == dir
          }

          def lc [] {
            ls | sort-by modified
          }

          def ftext [pattern: string] {
            ls -a **/* 
            | where type == "file"
            | each { |file|
              try {
                open $file.name 
                | lines 
                | enumerate 
                | each { |line|
                  if ($line.item | str contains -i $pattern) {
                    {
                      file: $file.name,
                      line: ($line.index + 1),
                      text: $line.item
                    }
                  }
                }
                | compact
              } catch {
                []
              }
            }
            | flatten
          }

          def --env mkcd [path: string] {
            mkdir $path
            cd $path
          }
        '';
      };
    };
}
