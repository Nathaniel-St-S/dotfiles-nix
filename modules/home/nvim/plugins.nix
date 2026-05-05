{ ... }:
{
  flake.homeManagerModules.nvim =
    { pkgs, ... }:
    {
      programs.nixvim.plugins = {
        lsp = {
          enable = true;
          servers = {
            zls.enable = true;
            nixd.enable = true;
            bashls.enable = true;
            clangd.enable = true;
            lua_ls.enable = true;
            pyright.enable = true;
            tinymist.enable = true;
            marksman.enable = true;
            # cssls.enable = true;
            # emmet_language_server.enable = true;
            # html.enable = true;
            # jsonls.enable = true;
            # ts_ls.enable = true;
            # eslint.enable = true;
            # elmls.enable = true;
            # gopls.enable = true;
            # rust_analyzer = {
            #   enable = true;
            #   installCargo = true;
            #   installRustc = true;
            # };
          };
        };

        lint = {
          enable = true;
          autoInstall.enable = true;
          # autoInstall.enableWarnings = true;
          lintersByFt = {
            zig = [ "zig" ];
            c = [ "cppcheck" ];
            nix = [ "statix" ];
            python = [ "ruff" ];
            lua = [ "luacheck" ];
            sh = [ "shellcheck" ];
            bash = [ "shellcheck" ];
            markdown = [ "markdownlint" ];
          };
        };

        lazydev = {
          enable = true;
          settings.library = [
            {
              path = "\${3rd}/luv/library";
              words = [ "vim%.uv" ];
            }
            { path = "nixvim"; }
          ];
        };

        blink-cmp = {
          enable = true;
          settings = {
            keymap = {
              preset = "none";
              "<C-p>" = [
                "select_prev"
                "fallback"
              ];
              "<C-n>" = [
                "select_next"
                "fallback"
              ];
              "<Tab>" = [
                "accept"
                "snippet_forward"
                "fallback"
              ];
              "<S-Tab>" = [
                "snippet_backward"
                "fallback"
              ];
              "<C-e>" = [
                "cancel"
                "fallback"
              ];
              "<C-b>" = [
                "scroll_documentation_up"
                "fallback"
              ];
              "<C-f>" = [
                "scroll_documentation_down"
                "fallback"
              ];
              "<C-s>" = [
                "show_signature"
                "hide_signature"
                "fallback"
              ];
            };
            appearance.kind_icons = {
              Text = "󰉿";
              Method = "m";
              Function = "󰊕";
              Constructor = "";
              Field = "";
              Variable = "󰆧";
              Class = "󰌗";
              Interface = "";
              Module = "";
              Property = "";
              Unit = "";
              Value = "󰎠";
              Enum = "";
              Keyword = "󰌋";
              Snippet = "";
              Color = "󰏘";
              File = "󰈙";
              Reference = "";
              Folder = "󰉋";
              EnumMember = "";
              Constant = "󰇽";
              Struct = "";
              Event = "";
              Operator = "󰆕";
              TypeParameter = "󰊄";
            };
            completion = {
              list = {
                max_items = 10;
                selection = {
                  preselect = true;
                  auto_insert = false;
                };
              };
              menu = {
                border = "rounded";
                winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:BlinkCmpSel";
                direction_priority = [
                  "s"
                  "n"
                ];
              };
              documentation = {
                auto_show = true;
                auto_show_delay_ms = 500;
                window.border = "rounded";
              };
              ghost_text.enabled = false;
            };
            signature = {
              enabled = true;
              window.border = "rounded";
            };
            snippets.preset = "luasnip";
            sources = {
              default = [
                "lsp"
                "path"
                "snippets"
                "buffer"
              ];
              providers = {
                lsp = {
                  min_keyword_length = 2;
                };
                buffer = {
                  min_keyword_length = 3;
                };
                path = {
                  min_keyword_length = 2;
                };
                snippets = {
                  min_keyword_length = 2;
                };
              };
            };
            cmdline = {
              keymap = {
                preset = "none";
                "<C-p>" = [
                  "select_prev"
                  "fallback"
                ];
                "<C-n>" = [
                  "select_next"
                  "fallback"
                ];
                "<Tab>" = [
                  "accept"
                  "fallback"
                ];
                "<C-e>" = [
                  "cancel"
                  "fallback"
                ];
              };
              completion = {
                ghost_text.enabled = false;
                menu.auto_show = true;
              };
            };
          };
        };

        luasnip = {
          enable = true;
          settings = {
            history = true;
            updateevents = "TextChanged,TextChangedI";
            enable_autosnippets = true;
            store_selection_keys = "<Tab>";
          };
          fromSnipmate = [ { } ];
        };

        treesitter = {
          enable = true;
          nixvimInjections = true;
          folding.enable = true;
          settings = {
            highlight.enable = true;
            indent.enable = true;
          };
        };

        telescope.enable = true;

        gitsigns = {
          enable = true;
          settings.on_attach.__raw = ''
            function(_) vim.cmd("redrawstatus") end
          '';
        };

        web-devicons.enable = true;

        nvim-colorizer = {
          enable = true;
          settings = {
            filetypes = [
              "html"
              "json"
              "kdl"
              "css"
              "scss"
              "toml"
              "yaml"
              "nix"
              "sass"
              "less"
              "typescript"
              "javascript"
              "lua"
              "zig"
              "rust"
              "c"
              "go"
              "bash"
              "sh"
              "zsh"
              "nu"
              "text"
              "conf"
            ];
            user_default_options = {
              RGB = true;
              RRGGBB = true;
              names = false;
              RRGGBBAA = true;
              AARRGGBB = true;
              rgb_fn = true;
              hsl_fn = true;
              css = true;
              css_fn = true;
              tailwind = true;
              mode = "background";
              sass = {
                enabled = true;
                parsers = [ "css" ];
              };
            };
          };
        };

        mini-indentscope = {
          enable = true;
          settings = {
            symbol = "│";
            options.try_as_border = true;
          };
        };

        dap = {
          enable = true;
          adapters.executables.codelldb.command = "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";
          configurations = {
            c = [
              {
                name = "Launch";
                type = "codelldb";
                request = "launch";
                program.__raw = ''
                  function()
                    return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
                  end
                '';
                cwd.__raw = "vim.fn.getcwd()";
                stopOnEntry = false;
              }
            ];
            zig = [
              {
                name = "Launch";
                type = "codelldb";
                request = "launch";
                program.__raw = ''
                  function()
                    return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/zig-out/bin/", "file")
                  end
                '';
                cwd.__raw = "vim.fn.getcwd()";
                stopOnEntry = false;
              }
            ];
          };
        };
        dap-ui.enable = true;

        mini-pairs.enable = true;

        tmux-navigator.enable = true;

        typst-vim.enable = true;
        typst-preview.enable = true;

        render-markdown.enable = true;
        markdown-preview.enable = true;

        yuck.enable = true;
        oil.enable = true;
      };

      programs.nixvim.extraFiles = {
        "ftplugin/typst.lua".text = ''
          require("mini.pairs").map_buf(0, "i", "$", { action = "closeopen", pair = "$$" })
        '';
        "ftplugin/zig.lua".text = ''
          require("mini.pairs").map_buf(0, "i", "|", { action = "closeopen", pair = "||" })
        '';
      };

      programs.nixvim.extraConfigLua = /* lua */ ''
        require("pywal16").setup()
        vim.cmd.colorscheme("pywal16")

        vim.api.nvim_set_hl(0, "BlinkCmpSel", { bold = true, italic = true })
        vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelpActiveParameter",
          { bold = true, italic = true, underdotted = true })
      '';
    };
}
