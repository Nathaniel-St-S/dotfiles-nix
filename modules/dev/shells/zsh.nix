_: {
  flake.modules.zsh = {
    system = {
      programs.zsh = {
        enable = true;
        shellInit = ''
          export ZDOTDIR="$HOME/.config/zsh"
        '';
      };
    };

    home =
      {
        config,
        pkgs,
        flakePath,
        ...
      }:
      {
        home = {
          sessionVariables.ZDOTDIR = "$HOME/.config/zsh";
          file.".zshenv".enable = false;

          packages = with pkgs; [
            tree
          ];
        };

        programs.zsh = {
          enable = true;
          enableCompletion = true;
          autosuggestion.enable = true;
          syntaxHighlighting.enable = true;
          dotDir = "${config.xdg.configHome}/zsh";

          shellGlobalAliases = {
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

          shellAliases = {
            switch = "nh os switch -t --diff full";
            build = "nh os build -t --diff full";
            boot = "nh os boot -t --diff full";
            test = "nh os test -t --diff fufll";
            rollback = "nh os rollback";
            gcollect = "nh clean all --keep-since 7d --keep 3";
            gcollectd = "nh clean all --nogcroots";
            flakeup = "nix flake update --flake ${flakePath}";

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

            home = "cd ~";
            pre = "cd -";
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
            gco = "git checkout";

            x = "exit";
            halt = "sudo halt";
            reboot = "sudo reboot";
            shutdown = "sudo shutdown";
            poweroff = "sudo poweroff";
          };

          initContent = /* zsh */ ''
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

            ftext() {
              grep -iIHrn --color=always "$1" . | less -r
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
  };
}
