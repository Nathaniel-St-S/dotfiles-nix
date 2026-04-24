{ ... }:
{
  flake.nixosModules.nvim =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      home-manager.users.${username} =
        { ... }:
        {
          programs.nixvim.plugins = {
            lsp = {
              enable = true;
              servers = {
                nixd.enable = true;
                bashls.enable = true;
                clangd.enable = true;
                tinymist.enable = true;
                lua_ls.enable = true;
                marksman.enable = true;
                zls.enable = true;
                pyright.enable = true;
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

            typst-preview = {
              enable = true;
              settings = { };
            };
            markdown-preview.enable = true;
            yuck.enable = true;
            oil.enable = true;
          };

          programs.nixvim.extraConfigLua = /* lua */ ''
            require("pywal16").setup()
            vim.cmd.colorscheme("pywal16")

            vim.api.nvim_set_hl(0, "BlinkCmpSel", { bold = true, italic = true })
            vim.api.nvim_set_hl(0, "BlinkCmpSignatureHelpActiveParameter",
              { bold = true, italic = true, underdotted = true })

            vim.api.nvim_create_autocmd("FileType", {
              pattern  = { "nix", "markdown" },
              callback = function()
                require("otter").activate(
                  { "lua", "bash", "python", "html", "css", "nix" }, true, true)
              end,
            })

            vim.lsp.enable("racket_langserver")
          '';
        };
    };
}
