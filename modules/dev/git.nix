_: {
  flake.modules.git.home =
    {
      lib,
      inputs,
      pkgs,
      config,
      ...
    }:
    {
      home.packages = with pkgs; [
        wget
        curl
        difftastic
      ];

      xdg.configFile."git/allowed_signers".text =
        let
          hostsDir = "${inputs.secrets}/hosts";
          hosts = lib.attrNames (
            lib.filterAttrs (
              name: type: type == "directory" && builtins.pathExists "${hostsDir}/${name}/ssh-key.pub"
            ) (builtins.readDir hostsDir)
          );
          keyFor = h: lib.removeSuffix "\n" (builtins.readFile "${hostsDir}/${h}/ssh-key.pub");
        in
        lib.concatMapStrings (h: "${config.programs.git.settings.user.email} ${keyFor h}\n") hosts;

      programs.git = {
        enable = true;

        signing = {
          key = "${config.home.homeDirectory}/.ssh/id_ed25519";
          signByDefault = true;
        };

        settings = {
          user = {
            name = "Nathaniel-St-S";
            email = "savoury.nathaniel@gmail.com";
          };

          init.defaultBranch = "master";

          core = {
            compression = 9;
            whitespace = "error";
            preloadindex = true;
          };

          push = {
            default = "current";
            autoSetupRemote = true;
            followTags = true;
          };

          pull = {
            default = "current";
            rebase = true;
          };

          rebase = {
            autoStash = true;
            missingCommitsCheck = "warn";
          };

          branch.sort = "-committerdate";
          tag.sort = "-taggerdate";

          status = {
            branch = true;
            showStash = true;
            showUntrackedFiles = "all";
          };

          diff = {
            context = 3;
            renames = "copies";
            interHunkContext = 10;
            external = "difft";
            tool = "nvimdiff";
          };

          difftool = {
            prompt = false;
          };

          "difftool \"nvimdiff\"" = {
            cmd = ''nvim -d "$REMOTE" "$LOCAL"'';
          };

          gpg = {
            format = "ssh";
            "ssh".allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
          };

          alias = {
            dl = "-c diff.external=difft log -p --ext-diff";
            ds = "-c diff.external=difft show --ext-diff";
            count-lines = "! git log --author=\"$1\" --pretty=tformat: --numstat | awk '{ add += $1; subs += $2; loc += $1 - $2 } END { printf \"added lines: %s, removed lines: %s, total lines: %s\\n\", add, subs, loc }' #";
            diffs = "!git log --graph --decorate --color=always --pretty=format:'%h %C(auto)%d%Creset %s %Cgreen(%cr)%Creset %Cblue[%an]' | awk '{ for(i=1; i<=NF; i++) { if(''$i ~ /^[0-9a-f]{7,}''$/) { print ''$i \"\\t\" ''$0; break } } }' | fzf --ansi --reverse --delimiter=''$'\\t' --with-nth=2.. --preview 'git --no-pager show --color=always {1}' --preview-window=right:50%";
            browse = "!git log --graph --decorate --color=always --pretty=format:'%h %C(auto)%d%Creset %s %Cgreen(%cr)%Creset %Cblue[%an]' | awk '{ for(i=1; i<=NF; i++) { if(''$i ~ /^[0-9a-f]{7,}''$/) { print ''$i \"\\t\" ''$0; break } } }' | fzf --ansi --reverse --delimiter=''$'\\t' --with-nth=2.. --preview 'git --no-pager show --color=always {1}' --preview-window=right:70% --bind 'enter:execute(git checkout {1})+abort'";
          };
        };
      };
    };
}
