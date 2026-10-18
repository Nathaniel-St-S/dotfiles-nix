_: {
  flake.modules.vscode = {
    system = { pkgs, ... }: {
      my.allowedUnfreePackages = [
        "vscode"
        "vscode-extension-MS-python-vscode-pylance"
        "vscode-extension-github-copilot"
      ];
      environment.systemPackages = with pkgs; [
        vscode
        python3
        pyright
        ruff
        zig
        zls
        neovim
      ];
    };

    home =
      { config, pkgs, ... }:
      let
        # Build the pmndrs (Poimandres) theme directly from the Visual Studio Marketplace
        poimandres-theme = pkgs.vscode-utils.extensionFromVscodeMarketplace {
          name = "pmndrs";
          publisher = "pmndrs";
          version = "0.3.0";
          hash = "sha256-dnUExIBPeSiNcxQ2xqpw3tXRuKGZbU6ujXBA7SyryWE=";
        };
      in
      {
        my.persistence.directories = [
          ".config/Code"
          ".local/share/vscode"
          # The following path is already declared in Nextcloud.
          # If it is ever removed from Nextcloud, make sure to update it here.
          # ".local/share/keyrings"
          ".config/github-copilot"
        ];

        programs.vscode = {
          enable = true;
          package = pkgs.vscode-with-extensions.override {
            vscode = pkgs.vscode.override {
              commandLineArgs = "--password-store=gnome-libsecret";
            };

            vscodeExtensions =
              (with pkgs.vscode-extensions; [
                # --- Language & Core ---
                vadimcn.vscode-lldb
                asvetliakov.vscode-neovim # Embedded Neovim extension
                ms-python.python # Python base support
                ms-python.vscode-pylance # Python language server / intellisense
                charliermarsh.ruff # Python linter + formatter
                ziglang.vscode-zig # Zig language support
                jnoortheen.nix-ide # Nix language support
                elmtooling.elm-ls-vscode # Elm language support

                # --- AI Completion & Chat ---
                github.copilot-chat # Copilot Chat panel & inline edit

                # --- Productivity & Diagnostics ---
                usernamehw.errorlens
                myriad-dreamin.tinymist
                yzhang.markdown-all-in-one
                tamasfe.even-better-toml
                eamodio.gitlens
                pkief.material-icon-theme
              ])
              ++ [
                poimandres-theme
              ];
          };
          profiles = {
            default = {
              userSettings = {
                # --- Security ---
                "security.workspace.trust.enabled" = false;

                # --- Autocomplete & IntelliSense Triggers ---
                "editor.inlineSuggest.enabled" = true;
                "editor.suggestOnTriggerCharacters" = true;
                "editor.quickSuggestions" = {
                  "other" = "on";
                  "comments" = "on";
                  "strings" = "on";
                };
                "editor.acceptSuggestionOnEnter" = "on";
                "editor.tabCompletion" = "on";

                # --- GitHub Copilot Configuration ---
                "github.copilot.enable" = {
                  "*" = true;
                  "plaintext" = true;
                  "markdown" = true;
                  "scminput" = false;
                };
                "github.copilot.editor.enableAutoCompletions" = true;
                "inlineChat.defaultModel" = "Gemini 3.8 Flash (gemini)";
                "chat.utilityModel" = "Gemini 3.8 Flash (gemini)";
                "chat.utilitySmallModel" = "Gemini 3.5 Flash Lite (gemini)";
                "inlineChat.askInChat" = false;

                # --- Workbench & Aesthetics ---
                "workbench.colorTheme" = "poimandres";
                "editor.fontSize" = 14;
                "editor.formatOnSave" = true;

                # --- Neovim Integration ---
                "extensions.experimental.affinity" = {
                  "asvetliakov.vscode-neovim" = 1;
                };
                "vscode-neovim.neovimExecutablePaths.linux" = "${pkgs.neovim}/bin/nvim";
                "vscode-neovim.neovimInitVimPaths.linux" = "${config.xdg.configHome}/vscode-nvim/init.lua"; # Optional custom init.lua

                # --- Python Setup (Pyright + Ruff) ---
                "python.analysis.indexing" = true;
                "python.defaultInterpreterPath" = "${pkgs.python3}/bin/python";
                "python.analysis.typeCheckingMode" = "basic";
                "[python]" = {
                  "editor.defaultFormatter" = "charliermarsh.ruff";
                  "editor.codeActionsOnSave" = {
                    "source.organizeImports" = "explicit";
                    "source.fixAll.ruff" = "explicit";
                  };
                };

                # --- Zig Setup (ZLS) ---
                "zig.path" = "${pkgs.zig}/bin/zig";
                "zig.zls.path" = "${pkgs.zls}/bin/zls";
                "zig.startZls" = true;
                "[zig]" = {
                  "editor.defaultFormatter" = "ziglang.vscode-zig";
                };
              };
            };
          };
        };
        xdg.configFile."vscode-nvim/init.lua".text = /* lua */ ''
          if not vim.g.vscode then return end

          local vscode = require("vscode")
          local map = vim.keymap.set
          local o = { noremap = true, silent = true }

          vim.g.mapleader = " "
          vim.g.maplocalleader = " "

          -- Core editing options ported from your Nixvim config
          vim.opt.clipboard = "unnamedplus"
          vim.opt.ignorecase = true
          vim.opt.smartcase = true
          vim.opt.scrolloff = 15
          vim.opt.sidescrolloff = 15

          -- 
          -- Standard Keymaps
          --
          map("n", "<leader>h", ":let @/ = '''<CR>", o)
          map("n", "<leader>p", '"0p', o)
          map("n", "x", '"_x', o)

          map("v", "p", '"_dP', o)
          map("v", "<", "<gv", o)
          map("v", ">", ">gv", o)
          map("v", "=", "=gv", o)

          -- Centered scrolling & searching
          map("n", "<C-d>", "<C-d>zz", o)
          map("n", "<C-u>", "<C-u>zz", o)
          map("n", "n", "nzzzv", o)
          map("n", "N", "Nzzzv", o)

          -- Move lines
          map("n", "<M-j>", ":m .+1<CR>==", o)
          map("n", "<M-k>", ":m .-2<CR>==", o)
          map("v", "<M-j>", ":m '>+1<CR>gv=gv", o)
          map("v", "<M-k>", ":m '<-2<CR>gv=gv", o)

          --
          -- VSCode Command Delegations
          -- (Bridging your Nixvim workflow to VSCode's UI)
          --

          -- Oil -> VSCode Explorer
          map("n", "<leader>e", function() vscode.call("workbench.view.explorer") end, o)

          -- Window & Split Management
          map("n", "<leader>wc", function() vscode.call("workbench.action.closeActiveEditor") end, o)
          map("n", "<leader>ws", function() vscode.call("workbench.action.splitEditorDown") end, o)
          map("n", "<leader>wv", function() vscode.call("workbench.action.splitEditor") end, o)
          map("n", "<C-h>", function() vscode.call("workbench.action.navigateLeft") end, o)
          map("n", "<C-j>", function() vscode.call("workbench.action.navigateDown") end, o)
          map("n", "<C-k>", function() vscode.call("workbench.action.navigateUp") end, o)
          map("n", "<C-l>", function() vscode.call("workbench.action.navigateRight") end, o)

          -- LSP (Formatting, Diagnostics, Definitions)
          map("n", "<leader>f", function() vscode.call("editor.action.formatDocument") end, o)
          map("n", "<leader>o", function() vscode.call("editor.action.showHover") end, o)
          map("n", "<leader>ln", function() vscode.call("editor.action.marker.next") end, o)
          map("n", "<leader>lp", function() vscode.call("editor.action.marker.prev") end, o)
          map("n", "<leader>td", function() vscode.call("editor.action.revealDefinition") end, o)
          map("n", "<leader>tr", function() vscode.call("editor.action.referenceSearch.trigger") end, o)

          -- Telescope Equivalents
          map("n", "<leader>T", function() vscode.call("workbench.action.quickOpen") end, o)
          map("n", "<leader>tf", function() vscode.call("workbench.action.quickOpen") end, o)
          map("n", "<leader>tg", function() vscode.call("workbench.action.quickOpen") end, o)
          map("n", "<leader>tl", function() vscode.call("workbench.action.findInFiles") end, o)
          map("n", "<leader>tb", function() vscode.call("workbench.action.showAllEditors") end, o)
          map("n", "<leader>tc", function() vscode.call("workbench.action.showCommands") end, o)

          -- DAP Equivalents (Debugging)
          map("n", "<leader>dc", function() vscode.call("workbench.action.debug.start") end, o)
          map("n", "<leader>dt", function() vscode.call("workbench.action.debug.stop") end, o)
          map("n", "<leader>db", function() vscode.call("editor.debug.action.toggleBreakpoint") end, o)
          map("n", "<leader>di", function() vscode.call("workbench.action.debug.stepInto") end, o)
          map("n", "<leader>ds", function() vscode.call("workbench.action.debug.stepOver") end, o)
          map("n", "<leader>do", function() vscode.call("workbench.action.debug.stepOut") end, o)

          -- Gitsigns Equivalents
          map("n", "<leader>gb", function() vscode.call("editor.action.dirtydiff.next") end, o)

          -- Custom TODO/Tag jumps using VSCode native search
          local todo_tags = {
            { key = "t", tag = "TODO"  },
            { key = "f", tag = "FIXME" },
            { key = "e", tag = "ERROR" },
            { key = "h", tag = "HACK"  },
            { key = "n", tag = "NOTE"  },
          }
          for _, item in ipairs(todo_tags) do
            map("n", "]n" .. item.key, function() vim.fn.search([[\<]] .. item.tag .. [[\>]], "W")  end, o)
            map("n", "[n" .. item.key, function() vim.fn.search([[\<]] .. item.tag .. [[\>]], "bW") end, o)
          end
        '';
      };
  };
}
