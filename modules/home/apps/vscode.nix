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
          package = pkgs.vscode.override {
            commandLineArgs = ''
              --extensions-dir ''${XDG_DATA_HOME:-$HOME/.local/share}/vscode/extensions
              --password-store=gnome-libsecret
            '';
          };
          profiles = {
            default = {
              userSettings = {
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

                # --- Workbench & Aesthetics ---
                "workbench.colorTheme" = "poimandres";
                "editor.fontSize" = 14;
                "editor.formatOnSave" = true;

                # --- Neovim Integration ---
                "vscode-neovim.neovimExecutablePaths.linux" = "${pkgs.neovim}/bin/nvim";
                "vscode-neovim.neovimInitVimPaths.linux" = "${config.xdg.configHome}/nvim/init.lua"; # Optional custom init.lua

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
              extensions =
                (with pkgs.vscode-extensions; [
                  asvetliakov.vscode-neovim # Embedded Neovim extension
                  ms-python.python # Python base support
                  ms-python.vscode-pylance # Python language server / intellisense
                  charliermarsh.ruff # Python linter + formatter
                  ziglang.vscode-zig # Zig language support
                  jnoortheen.nix-ide # Nix language support

                  # --- AI Completion & Chat ---
                  github.copilot # Ghost-text code suggestions
                  github.copilot-chat # Copilot Chat panel & inline edit
                ])
                ++ [
                  poimandres-theme
                ];
            };
          };
        };
      };
  };
}
