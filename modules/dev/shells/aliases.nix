_: {
  local.modules.shell-aliases.home =
    {
      lib,
      config,
      pkgs,
      flakePath,
      ...
    }:
    {
      options.my.shell.aliases = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Common shell aliases.";
      };

      config = {
        home.packages = with pkgs; [
          tree
        ];

        my.shell.aliases = {
          switch = "nh os switch -t --diff full";
          boot = "nh os boot -t --diff full";
          build = "nh os build -t --diff full";
          ntest = "nh os test -t --diff full";
          rollback = "nh os rollback";
          gcollect = "nh clean all --keep-since 7d --keep 3";
          gcollectd = "nh clean all --nogcroots";
          flakeup = "nix flake update --flake ${flakePath}";

          mv = "mv -i -v";
          cp = "cp -i -v";
          ln = "ln -i -v";
          chown = "chown --preserve-root";
          chmod = "chmod --preserve-root";
          chgrp = "chgrp --preserve-root";

          home = "cd ~";
          pre = "cd -";
          treed = "tree -CAFd";
          tree = "tree -aCAFl -I .git/ --dirsfirst -L 3";

          please = "sudo ";
          grep = "grep -i --color=always";
          diff = "diff --color=always";
          meminfo = "free -h -m -l -t";
          xopen = "xdg-open";

          x = "exit";
          halt = "sudo halt";
          reboot = "sudo reboot";
          shutdown = "sudo shutdown";
          poweroff = "sudo poweroff";

          gs = "git status --short";
          gsh = "git show";
          gcp = "git cherry-pick";
          gdt = "git difftool";
          ga = "git add";
          gc = "git commit";
          gp = "git push";
          gu = "git pull";
          gb = "git branch";
          gi = "git init";
          gw = "git switch";
          gco = "git checkout";
        };

        programs.zsh.shellAliases = config.my.shell.aliases;
        programs.nushell.shellAliases = config.my.shell.aliases;
      };
    };
}
