{ ... }:
{
  flake.modules.homeManager.nvim =
    { pkgs, osConfig, username, ... }:
    let
      hostname = osConfig.networking.hostName;
    in
    {
      programs.nixvim = {
        plugins = {

          # ── LSP ───────────────────────────────────────────────────────────────
          lsp = {
            enable = true;
            servers = {
              nixd = {
                enable = true;
                settings.nixd = {
                  formatting = {
                    command = "nixfmt";
                  };
                  nixpkgs.expr = ''
                    let flake = builtins.getFlake "path:/home/${username}/dotfiles"; in flake.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}
                  '';
                  options = {
                    nixos."expr" = ''
                      (builtins.getFlake "path:/home/${username}/dotfiles").nixosConfigurations.${hostname}.options
                    '';
                    "home-manager"."expr" = ''
                      (builtins.getFlake "path:/home/${username}/dotfiles").nixosConfigurations.${hostname}.options.home-manager.users.type.getSubOptions []
                    '';
                  };
                };
              };

              bashls.enable = true;
              clangd.enable = true;
              tinymist.enable = true;
              lua_ls.enable = true;
              marksman.enable = true;

              cssls = {
                enable = true;
                package = null;
              };

              emmet_language_server = {
                enable = true;
                package = null;
              };

              html = {
                enable = true;
                package = null;
              };

              jsonls = {
                enable = true;
                package = null;
              };

              pyright = {
                enable = true;
                package = null;
              };

              ts_ls = {
                enable = true;
                package = null;
              };

              eslint = {
                enable = true;
                package = null;
              };

              elmls = {
                enable = true;
                package = null;
              };

              gopls = {
                enable = true;
                package = null;
              };

              zls = {
                enable = true;
              };

              rust_analyzer = {
                enable = true;
                package = null;
                installCargo = false;
                installRustc = false;
              };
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

          # ── Completion ────────────────────────────────────────────────────────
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

          # ── Treesitter ────────────────────────────────────────────────────────
          treesitter = {
            enable = true;
            settings = {
              highlight.enable = true;
              indent.enable = true;
            };
            grammarPackages = pkgs.vimPlugins.nvim-treesitter.allGrammars;
          };

          treesitter-textobjects = {
            enable = true;
            settings = {
              move.set_jumps = true;
              select = {
                lookahead = true;
                selection_modes = {
                  "@parameter.outer" = "v";
                  "@function.outer" = "V";
                  "@class.outer" = "<c-v>";
                };
                include_surrounding_whitespace = true;
              };
            };
          };

          # ── Fuzzy finding ─────────────────────────────────────────────────────
          telescope.enable = true;

          # ── Git ───────────────────────────────────────────────────────────────
          gitsigns = {
            enable = true;
            settings.on_attach.__raw = ''
              function(_)
                vim.cmd("redrawstatus")
              end
            '';
          };

          # ── UI helpers ────────────────────────────────────────────────────────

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

          mini = {
            enable = true;
            modules = {
              indentscope = {
                symbol = "│";
                try_as_border = true;
              };
            };
          };

          # ── LSP embedded code blocks ──────────────────────────────────────────
          otter = {
            enable = true;
            settings = {
              buffers = {
                set_filetype = true;
                write_to_disk = false;
              };
              handle_leading_whitespace = true;
            };
          };

          # ── Previewers ────────────────────────────────────────────────────────
          typst-preview = {
            enable = true;
            settings = { };
          };

          markdown-preview.enable = true;

          # ── Syntax ───────────────────────────────────────────────────────────
          yuck.enable = true;

        };

        extraConfigLua = /* lua */ ''
          -- ── Colorscheme ───────────────────────────────────────────────────────
          require("pywal16").setup()
          vim.cmd.colorscheme("pywal16")

          -- ── Blink highlights ─────────────────────────────────────────────────
          vim.api.nvim_set_hl(0, "BlinkCmpSel", { bold = true, italic = true })
          vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelpActiveParameter",
            { bold = true, italic = true, underdotted = true })

          -- ── Treesitter ────────────────────────────────
          vim.api.nvim_create_autocmd("FileType", {
            callback = function(event)
              local ok, _ = pcall(vim.treesitter.start, event.buf)
              if not ok then return end
              vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end,
          })

          -- ── Filetype registrations ───────────────────────────────────────────
          vim.filetype.add({ extension = { rasi = "rasi", yuck = "yuck" } })
          vim.treesitter.language.register("markdown", "mdx")
          -- vim.treesitter.language.register("rasi", "rasi")

          -- ── Treesitter textobject ────────────────────────────────────
          local move = require("nvim-treesitter-textobjects.move")
          local sel  = require("nvim-treesitter-textobjects.select")

          vim.keymap.set({ "n", "x", "o" }, "[f", function()
            move.goto_previous_start("@function.outer", "textobjects")
          end)
          vim.keymap.set({ "n", "x", "o" }, "]f", function()
            move.goto_next_start("@function.outer", "textobjects")
          end)
          vim.keymap.set({ "n", "x", "o" }, "[F", function()
            move.goto_previous_end("@function.outer", "textobjects")
          end)
          vim.keymap.set({ "n", "x", "o" }, "[[", function()
            move.goto_previous_start("@class.outer", "textobjects")
          end)
          vim.keymap.set({ "n", "x", "o" }, "][", function()
            move.goto_next_start("@class.outer", "textobjects")
          end)

          vim.keymap.set({ "x", "o" }, "af", function()
            sel.select_textobject("@function.outer", "textobjects")
          end)
          vim.keymap.set({ "x", "o" }, "if", function()
            sel.select_textobject("@function.inner", "textobjects")
          end)
          vim.keymap.set({ "x", "o" }, "ac", function()
            sel.select_textobject("@class.outer", "textobjects")
          end)
          vim.keymap.set({ "x", "o" }, "ic", function()
            sel.select_textobject("@class.inner", "textobjects")
          end)
          vim.keymap.set({ "x", "o" }, "as", function()
            sel.select_textobject("@local.scope", "textobjects")
          end)

          -- ── Otter ──────────────────────────────────
          vim.api.nvim_create_autocmd("FileType", {
            pattern  = { "nix", "markdown" },
            callback = function()
              require("otter").activate(
                { "lua", "bash", "python", "html", "css", "nix" },
                true, true
              )
            end,
          })

          -- ── Racket LSP ─────────────────────────────
          vim.lsp.enable("racket_langserver")
        '';
      };
    };
}
