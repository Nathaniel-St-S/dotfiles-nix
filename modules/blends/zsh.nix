{ ... }:
{
  flake.nixosModules.zsh =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      persist.home.files = [
        ".config/zsh/.zsh_history"
      ];

      programs.zsh = {
        enable = true;
        shellInit = ''
          export ZDOTDIR="$HOME/.config/zsh"
        '';
      };

      home-manager.users.${username} =
        { pkgs, config, ... }:
        {
          home.sessionVariables.ZDOTDIR = "$HOME/.config/zsh";

          home.packages = with pkgs; [
            zoxide
            fzf
            bat
            tree
          ];
          programs.zsh = {
            enable = true;
            enableCompletion = true;
            autosuggestion.enable = true;
            syntaxHighlighting.enable = true;
            dotDir = "${config.xdg.configHome}/zsh";
          };

          programs.zsh.shellGlobalAliases = {
            NE = "2>/dev/null";
            DN = "> /dev/null";
            NUL = ">/dev/null 2>&1";
            JQ = "| jq";
            CB = "| wl-copy";
            C = "| column";
            G = "| grep";
            L = "| less";
            M = "| more";
            T = "| tee";
          };

          programs.zsh.shellAliases = {
            switch = "nh os switch --show-trace";
            build = "nh os build";
            test = "nh os test";
            rollback = "nh os rollback";
            gcollect = "nh clean all --keep-since 7d --keep 3";
            gcollectd = "nh clean all --nogcroots";
            flakeup = "nix flake update";
            optimize = "sudo nix-store --optimize";

            mkdir = "mkdir -p -v";
            path = "echo -e \${PATH//:/\\\\n}";
            sudo = "sudo ";
            please = "sudo ";

            meminfo = "free -h -m -l -t";
            lsize = "du -hs .[^.]* | sort -rh";

            mv = "mv -i -v";
            cp = "cp -i -v";
            ln = "ln -i -v";
            chown = "chown --preserve-root";
            chmod = "chmod --preserve-root";
            chgrp = "chgrp --preserve-root";
            rm = "rm -I -v --preserve-root";

            cat = "bat --style=plain -P --color=always";
            bat = "bat --style=numbers,changes --color=always";

            home = "cd ~";
            last = "cd -";
            "cd.." = "cd ..";
            ".." = "cd ..";
            "..." = "cd ../..";
            "...." = "cd ../../..";
            "....." = "cd ../../../..";

            ls = "ls -aFh --color=always --group-directories-first";
            lc = "ls -ltcrh";
            lu = "ls -lturh";
            lt = "ls -ltrh";
            ll = "ls -Fls";
            lf = "ls -l |grep -E -v '^d'";
            ldir = "ls -l |grep -E '^d'";

            tree = "tree -aCAhFl -I .git/ --dirsfirst -L 3";
            treed = "tree -CAFd";

            gs = "git status --short";
            gsh = "git show";
            gcp = "git cherry-pick";
            gd = "git diff --output-indicator-new=' ' --output-indicator-old=' '";
            gdt = "git difftool";
            ga = "git add";
            gc = "git commit";
            gp = "git push";
            gu = "git pull";
            gl = "git log --graph --date=format:\"%d/%m/%y\" --pretty=format:\"%C(yellow)%h%Creset %C(white)%ad%Creset %C(bold)%s %C(bold green)%D%Creset%n\"";
            gb = "git branch";
            gi = "git init";
            gw = "git switch";
            go = "git checkout";

            x = "exit";
            halt = "sudo halt";
            reboot = "sudo reboot";
            shutdown = "sudo shutdown";
            poweroff = "sudo poweroff";
          };

          programs.zsh.initContent = /* zsh */ ''
            bindkey -e
            bindkey '^p' history-search-backward
            bindkey '^n' history-search-forward
            bindkey '^a' beginning-of-line
            bindkey '^e' end-of-line
            bindkey '^d' kill-line
            bindkey '^j' backward-word
            bindkey '^k' forward-word
            bindkey '^H' backward-kill-word
            bindkey '^f' forward-char
            bindkey '^b' backward-char

            # Searches for text in all files in the current folder
            ftext() {
              grep -iIHrn --color=always "$1" . | less -r
            }

            # Extracts any archive(s)
            extract() {
              for archive in "$@"; do
                if [ -f "$archive" ]; then
                  case $archive in
                  *.tar.bz2) tar xvjf $archive ;;
                  *.tar.gz) tar xvzf $archive ;;
                  *.bz2) bunzip2 $archive ;;
                  *.rar) rar x $archive ;;
                  *.gz) gunzip $archive ;;
                  *.tar) tar xvf $archive ;;
                  *.tbz2) tar xvjf $archive ;;
                  *.tgz) tar xvzf $archive ;;
                  *.zip) unzip $archive ;;
                  *.Z) uncompress $archive ;;
                  *.7z) 7z x $archive ;;
                  *) echo "don't know how to extract '$archive'..." ;;
                  esac
                else
                  echo "'$archive' is not a valid file!"
                fi
              done
            }

            function up {

              local counter=''${1:-1}
              local dirup="../"
               local out=""

               while (( counter > 0 )); do
                 let counter--
                 out="''${out}$dirup"
               done

               cd $out
            }

            # Make a new directory and cd into it
            mkcd() {
              case "$1" in
                */..|*/../) cd -- "$1";; 
                /*/../*) (cd "''${1%/../*}/.." && mkdir -p "./''${1##*/../}") && cd -- "$1";;
                /*) mkdir -p "$1" && cd "$1";;
                */../*) (cd "./''${1%/../*}/.." && mkdir -p "./''${1##*/../}") && cd "./$1";;
                ../*) (cd .. && mkdir -p "''${1#.}") && cd "$1";;
                *) mkdir -p "./$1" && cd "./$1";;
              esac
            }
          '';

        };
    };

}
