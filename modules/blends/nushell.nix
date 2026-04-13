{ ... }:
{
  flake.nixosModules.nushell =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      persist.home.files = [
        ".config/nushell/history.sqlite3"
      ];

      home-manager.users.${username} =
        { pkgs, config, ... }:
        let
          dataDir = config.xdg.dataHome;
          cacheDir = config.xdg.cacheHome;
          configDir = config.xdg.configHome;
          homeDir = config.home.homeDirectory;
        in
        {
          home.packages = with pkgs; [
            zoxide
            fzf
            bat
            tree
          ];

          programs.nushell = {
            enable = true;

            extraEnv = /* nu */ ''
              $env.CARGO_HOME  = "${dataDir}/cargo"
              $env.RUSTUP_HOME = "${dataDir}/rustup"

              $env.GOPATH      = "${dataDir}/go"
              $env.GOCACHE     = "${cacheDir}/go-build"
              $env.GOMODCACHE  = "${cacheDir}/go-mod"

              $env.PIP_CACHE_DIR   = "${cacheDir}/pip"
              $env.PIP_CONFIG_FILE = "${configDir}/pip/pip.conf"
              $env.PIPX_HOME       = "${dataDir}/pipx"
              $env.PIPX_BIN_DIR    = "${dataDir}/pipx/bin"

              $env.NPM_CONFIG_INIT_MODULE = "${configDir}/npm/config/npm-init.js"
              $env.NPM_CONFIG_PREFIX      = "${dataDir}/npm"
              $env.NPM_CONFIG_CACHE       = "${cacheDir}/npm"
              $env.NPM_CONFIG_TMP         = ($env.XDG_RUNTIME_DIR? | default "/tmp" | path join "npm")

              $env._JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${configDir}/java"

              $env.GNUPGHOME       = "${dataDir}/gnupg"
              $env.WINEPREFIX      = "${dataDir}/wine"
              $env.GTK2_RC_FILES   = "${configDir}/gtk-2.0/gtkrc"
              $env.DOTNET_CLI_HOME = "${dataDir}/dotnet"
              $env.PULSE_COOKIE    = "${cacheDir}/pulse/cookie"
              $env.XCOMPOSECACHE   = "${cacheDir}/compose"

              $env.XCURSOR_THEME = "Bibata-Modern-Ice"
              $env.XCURSOR_SIZE  = "24"

              $env.EDITOR      = "nvim"
              $env.VISUAL      = "nvim"
              $env.SUDO_EDITOR = "nvim"

              $env._ZO_DATA_DIR = "${dataDir}/zoxide"

              $env.BAT_THEME = "ansi"

              $env.PATH = ($env.PATH | split row (char esep) | prepend [
                "${homeDir}/.local/bin"
                "${dataDir}/cargo/bin"
                "${dataDir}/go/bin"
                "${dataDir}/npm/bin"
                "${dataDir}/pipx/bin"
              ] | uniq)
            '';

            shellAliases = {
              wget = ''wget -c --hsts-file=($env.XDG_DATA_HOME | path join "wget-hsts")'';
              grep = "grep -i --color=always";
              diff = "diff --color=always";
              mkdir = "mkdir -v";
              xopen = "xdg-open";
              please = "sudo";

              meminfo = "free -h -m -l -t";

              mv = "mv -i -v";
              cp = "cp -i -v";
              ln = "ln -i -v";
              chown = "chown --preserve-root";
              chmod = "chmod --preserve-root";
              chgrp = "chgrp --preserve-root";
              rm = "rm -I -v";

              home = "cd ~";
              last = "cd -";

              ls = "ls -asd";
              lr = "ls -a **/*";
              lls = "ls -lad";

              tree = "tree -aCAFl -I .git/ --dirsfirst -L 3";
              treed = "tree -CAFd";

              switch = "nh os switch --show-trace";
              build = "nh os build";
              test = "nh os test";
              rollback = "nh os rollback";
              gcollect = "nh clean all --keep-since 7d --keep 3";
              gcollectd = "nh clean all --nogcroots";
              flakeup = "nix flake update";
              optimize = "sudo nix-store --optimize";

              x = "exit";
              halt = "sudo halt";
              reboot = "sudo reboot";
              shutdown = "sudo shutdown";
              poweroff = "sudo poweroff";

              gs = "git status --short";
              gsh = "git show";
              gcp = "git cherry-pick";
              gd = ''git diff --output-indicator-new=" " --output-indicator-old=" "'';
              gdt = "git difftool";
              ga = "git add";
              gc = "git commit";
              gp = "git push";
              gu = "git pull";
              gl = ''^git log --graph --date=format:"%d/%m/%y" --pretty=format:"%C(yellow)%h%Creset %C(white)%ad%Creset %C(bold)%s %C(bold green)%D%Creset%n"'';
              gb = "git branch";
              gi = "git init";
              gw = "git switch";
              go = "git checkout";
            };

            extraConfig = /* nu */ ''
              if ("${cacheDir}/wal/sequences" | path exists) {
                cat "${cacheDir}/wal/sequences"
                $env.LS_COLORS = "di=1;34:fi=1;37:ln=1;36:pi=40;33:so=1;35:bd=40;33;1:cd=40;33;1:or=40;31;1:mi=0:ex=1;32"
              }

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
                buffer_editor: "nvim"
              }

              # LS commands
              def lf [] {
                ls | where type == file
              }

              def ldir [] {
                ls | where type == dir
              }

              def lk [] {
                ls | sort-by size --reverse
              }

              def lc [] {
                ls | sort-by modified
              }

              # Searches for text in all files in the current folder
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

              # Extract archives
              def extract [...archives: string] {
                for archive in $archives {
                  if not ($archive | path exists) {
                    print $"'($archive)' is not a valid file!"
                    continue
                  }

                  match ($archive | path parse | get extension) {
                    "bz2" => { bunzip2 $archive }
                    "gz" => { gunzip $archive }
                    "zip" => { unzip $archive }
                    "Z" => { uncompress $archive }
                    "7z" => { 7z x $archive }
                    "rar" => { rar x $archive }
                    "tar" => { tar xvf $archive }
                    "tbz2" => { tar xvjf $archive }
                    "tgz" => { tar xvzf $archive }
                    _ => {
                      # Try to detect tar archives by full extension
                      if ($archive | str ends-with ".tar.bz2") {
                        tar xvjf $archive
                      } else if ($archive | str ends-with ".tar.gz") {
                        tar xvzf $archive
                      } else {
                        print $"Don't know how to extract '($archive)'..."
                      }
                    }
                  }
                }
              }

              # Make a new directory and cd into it
              def --env mkcd [path: string] {
                mkdir $path
                cd $path
              }
            '';
          };
        };
    };
}
