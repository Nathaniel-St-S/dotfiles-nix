_: {
  flake.nixosModules.obsidian =
    { pkgs, config, ... }:
    let
      username = config.my.username;

      obsidianGit = pkgs.stdenv.mkDerivation rec {
        pname = "obsidian-git";
        version = "2.38.1";

        src = pkgs.fetchurl {
          url = "https://github.com/Vinzent03/obsidian-git/releases/download/${version}/obsidian-git-${version}.zip";
          hash = "sha256-rlk3IbN10BuHS7FVyQX8bCBQtv7IInDOjS7647L57FA=";
        };

        nativeBuildInputs = [ pkgs.unzip ];

        sourceRoot = "obsidian-git";

        installPhase = ''
          mkdir -p "$out"
          cp main.js manifest.json "$out/"
          [ -f styles.css ] && cp styles.css "$out/" || true
        '';
      };

      obsidianFullCalendar = pkgs.stdenv.mkDerivation rec {
        pname = "obsidian-full-calendar";
        version = "0.10.7";

        src = pkgs.fetchurl {
          url = "https://github.com/obsidian-community/obsidian-full-calendar/releases/download/${version}/obsidian-full-calendar-${version}.zip";
          hash = "sha256-0PyqzqEb2kguFPlCMI34YccjjKAwUYsyYqfK8s9CopQ=";
        };

        nativeBuildInputs = [ pkgs.unzip ];

        sourceRoot = "obsidian-full-calendar";

        installPhase = ''
          mkdir -p "$out"
          cp main.js manifest.json "$out/"
          [ -f styles.css ] && cp styles.css "$out/" || true
        '';
      };

      obsidianTypst = pkgs.runCommand "obsidian-typst-0.10.0" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/fenjalien/obsidian-typst/releases/download/0.10.0/main.js";
            hash = "sha256-yTSZTJqRACbbzUD4jd/bLYSDqyo8ltqVuOQ0u3fnigU=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/fenjalien/obsidian-typst/releases/download/0.10.0/manifest.json";
            hash = "sha256-ERjshLIq6X8lJwJnKJCcBYvB8JgQo+eTWSIi0jUifwc=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/fenjalien/obsidian-typst/releases/download/0.10.0/styles.css";
            hash = "sha256-KMh/CXHifx1FHUSoyj7MjJW7refvqbcjpTyy2ID1ivc=";
          }
        } "$out/styles.css"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/fenjalien/obsidian-typst/releases/download/0.10.0/obsidian_typst_bg.wasm";
            hash = "sha256-yQCQXrsgEnmM4QNto/9oMvI/yxg5hYPKG3PF6fncUwI=";
          }
        } "$out/obsidian_typst_bg.wasm"
      '';

      obsidianAdvancedTables = pkgs.runCommand "obsidian-advanced-tables-0.22.1" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/tgrosinger/advanced-tables-obsidian/releases/download/0.22.1/main.js";
            hash = "sha256-vzlOEFjS9bwr+KzOa9RuyjVbIR+crmLBHO+NZXWYlCA=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/tgrosinger/advanced-tables-obsidian/releases/download/0.22.1/manifest.json";
            hash = "sha256-Y/5KqJ8XuEatfzmFISy/K+P1BDmR0SL/RVeJISlfYow=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/tgrosinger/advanced-tables-obsidian/releases/download/0.22.1/styles.css";
            hash = "sha256-xH6MXmbmvHbAW6YIE1rXvrhXfBAq1H/G0LpVPn3Nga8=";
          }
        } "$out/styles.css"
      '';

      obsidianEmojiToolbar = pkgs.runCommand "obsidian-emoji-toolbar-1.0.0" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/oliveryh/obsidian-emoji-toolbar/releases/download/1.0.0/main.js";
            hash = "sha256-AqSHxpzwqVh3LUJH926skH/z3roTqKBac2UbVBqz6hU=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/oliveryh/obsidian-emoji-toolbar/releases/download/1.0.0/manifest.json";
            hash = "sha256-BrxSKuzuwVjNp6nG9dIePBTBb2fF1wUPgkmfy72HKIY=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/oliveryh/obsidian-emoji-toolbar/releases/download/1.0.0/styles.css";
            hash = "sha256-pihVO26wLYavb/T4V2eGUdtouEznqM8IOPpkM1TXrUo=";
          }
        } "$out/styles.css"
      '';

      obsidianHomepage = pkgs.runCommand "obsidian-homepage-4.4.0" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/mirnovov/obsidian-homepage/releases/download/4.4.0/main.js";
            hash = "sha256-Qjnqr/ztJ/8udD//zu+nXhnM94TaX8GNvsaw9j8US5M=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/mirnovov/obsidian-homepage/releases/download/4.4.0/manifest.json";
            hash = "sha256-x2rJEGSCWOt2O0eW77YtVscBK9g1PMGm1Z3TT3AkZrE=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/mirnovov/obsidian-homepage/releases/download/4.4.0/styles.css";
            hash = "sha256-Pg23W+W+ZJUYjrQp9nhgbCe6OdG6l0NPhcLcOHwSdQg=";
          }
        } "$out/styles.css"
      '';

      obsidianCalendar = pkgs.runCommand "obsidian-calendar-1.5.10" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/liamcain/obsidian-calendar-plugin/releases/download/1.5.10/main.js";
            hash = "sha256-f7M56c+f2+WoAforirhbNmtbN3f70ZPLyHKLwncR0SU=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/liamcain/obsidian-calendar-plugin/releases/download/1.5.10/manifest.json";
            hash = "sha256-8+lYEzhkhRK6oS1bRYSQ9/02eRj3vba9hhcc5Xvn0Is=";
          }
        } "$out/manifest.json"
      '';

      obsidianExcalidraw = pkgs.runCommand "obsidian-excalidraw-2.22.0" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/zsviczian/obsidian-excalidraw-plugin/releases/download/2.22.0/main.js";
            hash = "sha256-j31dxTgigCCAWiVduWFbov24KpwOYIHxs37nwnUKs34=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/zsviczian/obsidian-excalidraw-plugin/releases/download/2.22.0/manifest.json";
            hash = "sha256-5HiL0AyYkPYsk51RZ27S6qOSdIpzjyktR3Id9v4QBVM=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/zsviczian/obsidian-excalidraw-plugin/releases/download/2.22.0/styles.css";
            hash = "sha256-VYGvZ9mozBM3dEIMeXTQOny8tevOIJ1ujgpT4AvePwA=";
          }
        } "$out/styles.css"
      '';

      obsidianTasks = pkgs.runCommand "obsidian-tasks-7.23.1" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/obsidian-tasks-group/obsidian-tasks/releases/download/7.23.1/main.js";
            hash = "sha256-fI3xbq/iMX+mHW3aJHtOi8RQ8F3pp88hXpVaAxiPiE8=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/obsidian-tasks-group/obsidian-tasks/releases/download/7.23.1/manifest.json";
            hash = "sha256-fLzETXzW22Wkmw2UIw+JvDhC/PioOFqO5ia5jY/UzYQ=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/obsidian-tasks-group/obsidian-tasks/releases/download/7.23.1/styles.css";
            hash = "sha256-tKlV/OX3z5UzSOVqlOmuyu43FxvZgzeaq79AyPWLLq4=";
          }
        } "$out/styles.css"
      '';

      minimalTheme = pkgs.runCommand "obsidian-minimal-theme-8.1.7" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-minimal/releases/download/8.1.7/theme.css";
            hash = "sha256-7kYQvCrskqSR47Zvw8boVN3N076Rq7n5qghw9q29+vg=";
          }
        } "$out/theme.css"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-minimal/releases/download/8.1.7/manifest.json";
            hash = "sha256-fnHG00+iDOr+Ua/xIg7mLpp/yVSFkuAdpg02aUUifgc=";
          }
        } "$out/manifest.json"
      '';

      obsidianMinimalSettings = pkgs.runCommand "obsidian-minimal-settings-8.2.1" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-minimal-settings/releases/download/8.2.1/main.js";
            hash = "sha256-L2fmepJsNDupQY6rSMoZzoKCFtKhufrJdWAO04JgAMk=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-minimal-settings/releases/download/8.2.1/manifest.json";
            hash = "sha256-TK+6P+2bcwyGyX7ss4Ce9VBHP+MxIwaG4fa99Ad15vM=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-minimal-settings/releases/download/8.2.1/styles.css";
            hash = "sha256-UAhHYNqSelv1rBudO5YNxS4dCjv2kOVN+PTXb4ISYow=";
          }
        } "$out/styles.css"
      '';

      obsidianHider = pkgs.runCommand "obsidian-hider-1.6.1" { } ''
        mkdir -p "$out"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-hider/releases/download/1.6.1/main.js";
            hash = "sha256-uDAZ379fFyLup4zhVOxhv2maxFg7hfczu1/eqxgvrlo=";
          }
        } "$out/main.js"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-hider/releases/download/1.6.1/manifest.json";
            hash = "sha256-lIE6bYqmgDt2MPbqTn7W5KjK+aDhb1fDuu9Jal+P/bk=";
          }
        } "$out/manifest.json"
        cp ${
          pkgs.fetchurl {
            url = "https://github.com/kepano/obsidian-hider/releases/download/1.6.1/styles.css";
            hash = "sha256-a2zQlsF1Gl8I6iUS4cus+fBx3d5ywGDY37yz2T/CgxY=";
          }
        } "$out/styles.css"
      '';
    in
    {
      my.allowedUnfreePackages = [ "obsidian" ];

      home-manager.users.${username} = {

        home.persistence."/persist".directories = [ ".config/obsidian" ];

        programs.obsidian = {
          enable = true;
          package = pkgs.symlinkJoin {
            name = "obsidian";
            paths = [ pkgs.obsidian ];
            buildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              wrapProgram "$out/bin/obsidian" \
                --unset PAGER \
                --unset GIT_PAGER
            '';
          };
          defaultSettings = {
            app = {
              "vimMode" = true;
              "showLineNumber" = true;
              "tabSize" = 2;
            };
            themes = [
              { pkg = minimalTheme; }
            ];
            communityPlugins = [
              {
                pkg = obsidianGit;
                settings = {
                  syncMethod = "rebase";
                  hunks.showSigns = true;
                };
              }
              {
                pkg = obsidianMinimalSettings;
                settings = {
                  darkStyle = "minimal-dark-black";
                  darkScheme = "minimal-dracula-dark";
                  colorfulHeadings = true;
                  colorfulActiveStates = true;
                  labeledNav = true;
                  focusMode = false;
                  textNormal = 20;
                };
              }
              {
                pkg = obsidianHider;
                settings = {
                  hideStatus = true;
                  hideScroll = true;
                };
              }
              # { pkg = obsidianExcalidraw; }
              # { pkg = obsidianTasks; }
              # { pkg = obsidianTypst; }
              { pkg = obsidianAdvancedTables; }
              # { pkg = obsidianFullCalendar; }
              # { pkg = obsidianEmojiToolbar; }
              { pkg = obsidianHomepage; }
              # { pkg = obsidianCalendar; }
            ];
          };
          vaults.notes = {
            enable = true;
            target = "Documents/Notes";
          };
        };
      };
    };
}
