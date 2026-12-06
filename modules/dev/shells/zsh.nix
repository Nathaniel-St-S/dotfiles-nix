_: {
  local.modules.zsh = {
    system = {
      programs.zsh = {
        enable = true;
        shellInit = ''
          export ZDOTDIR="$HOME/.config/zsh"
        '';
      };
    };

    home =
      { config, ... }:
      {
        home = {
          sessionVariables.ZDOTDIR = "$HOME/.config/zsh";
          file.".zshenv".enable = false;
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
            mkdir = "mkdir -p -v";
            path = "echo -e \${PATH//:/\\\\n}";
            sudo = "sudo ";

            lsize = "du -hs .[^.]* | sort -rh";

            rm = "rm -I -v --preserve-root";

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

            gd = "git diff --output-indicator-new=' ' --output-indicator-old=' '";
            gl = "git log --graph --date=format:\"%d/%m/%y\" --pretty=format:\"%C(yellow)%h%Creset %C(white)%ad%Creset %C(bold)%s %C(bold green)%D%Creset%n\"";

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
