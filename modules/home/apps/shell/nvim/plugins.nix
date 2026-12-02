_: {
  flake.modules.nvim.home =
    { pkgs, config, ... }:
    {
      programs.nixvim = {
        plugins = {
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
            grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
              nix
              c
              cpp
              zig
              python
              bash
              typst
              markdown
              markdown_inline
              lua
              vim
              vimdoc
              query
              regex
              nu
            ];
          };

          telescope = {
            enable = true;
            settings = {
              defaults.file_ignore_patterns = [
                "^.git/"
              ];
              pickers.find_files = {
                hidden = true;
                no_ignore = true;
              };
              live_grep.additional_args = [ "--hidden" ];
            };
          };

          gitsigns = {
            enable = true;
            settings.on_attach.__raw = ''
              function(_) vim.cmd("redrawstatus") end
            '';
          };

          web-devicons.enable = true;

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
          mini-ai.enable = true;
          mini-surround.enable = true;

          tmux-navigator.enable = true;

          typst-preview.enable = true;

          render-markdown.enable = true;
          markdown-preview.enable = true;

          oil = {
            enable = true;
            settings.view_options.show_hidden = true;
          };
        };

        extraFiles = {
          "ftplugin/typst.lua".text = ''
            require("mini.pairs").map_buf(0, "i", "$", { action = "closeopen", pair = "$$" })
          '';
          "ftplugin/zig.lua".text = ''
            require("mini.pairs").map_buf(0, "i", "|", { action = "closeopen", pair = "||" })
          '';
        };

        extraConfigLua = /* lua */ ''
          -- require("pywal16").setup()
          -- vim.cmd.colorscheme("pywal16")

          vim.api.nvim_set_hl(0, "BlinkCmpSel", { bold = true, italic = true })
          vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelpActiveParameter",
            { bold = true, italic = true, underdotted = true })

          require("tabout").setup({
            tabkey = "<Tab>",
            backwards_tabkey = "<S-Tab>",
            act_as_tab = true,
            act_as_shift_tab = false,
            default_tab = "<C-t>",
            default_shift_tab = "<C-d>",
            enable_backwards = true,
            completion = false,
            ignore_beginning = true,
            exclude = {},
            tabouts = {
              { open = "'", close = "'" },
              { open = "|", close = "|" },
              { open = "\"", close = "\"" },
              { open = "`", close = "`" },
              { open = "(", close = ")" },
              { open = "[", close = "]" },
              { open = "{", close = "}" },
            },
          })
        '';

        /*
          automatically fill in the boilerplate for the filetype when you make a brand new one
          ts awesome icl.
        */
        autoGroups.bufTemplate.clear = true;

        autoCmd =
          let
            # The xdg.nix file declares a couple of default templates used for these files
            templatesDir = config.xdg.userDirs.templates or "vim.fn.getenv('XDG_TEMPLATES_DIR')";

            makeTemplateCmd = ext: {
              event = [ "BufNewFile" ];
              pattern = [ "*.${ext}" ];
              group = "bufTemplate";
              callback.__raw = ''
                function()
                  local dir = ${
                    if builtins.isString templatesDir then "'${templatesDir}'" else "vim.fn.getenv('XDG_TEMPLATES_DIR')"
                  }
                  if dir == vim.NIL or dir == "" then dir = vim.fn.expand("~/Templates") end
                  
                  local full_path = string.format("%s/template.${ext}", dir)
                  if vim.fn.filereadable(full_path) == 1 then
                      vim.cmd(string.format("0r %s | $delete _", full_path))
                  end
                end
              '';
            };
          in
          [
            (makeTemplateCmd "typ")
            (makeTemplateCmd "c")
            (makeTemplateCmd "cpp")
            (makeTemplateCmd "clj")
            (makeTemplateCmd "elm")
            (makeTemplateCmd "java")
            (makeTemplateCmd "py")
            (makeTemplateCmd "rs")
            (makeTemplateCmd "zig")
          ];
      };
    };
}
