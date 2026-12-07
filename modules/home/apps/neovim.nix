{ inputs, ... }:
{
  local.modules.nvim.home =
    {
      pkgs,
      config,
      osConfig,
      flakePath,
      ...
    }:
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];

      my.persistence.directories = [
        ".local/share/nvim"
        ".local/state/nvim"
      ];

      programs.nixvim = {
        enable = true;
        # don't need it, and somehow it's broken???
        enableMan = false;
        /*
          they say they have their own version of packages they test on,
          and to not follow nixpkgs, but their shit breaks more than nixpkgs.
          just rage baiting at this point
        */
        withRuby = false;
        withPython3 = false;
        withPerl = false;
        withNodeJs = false;
        nixpkgs.source = inputs.nixpkgs;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
        vimdiffAlias = true;
        dependencies.git.enable = false;

        extraPlugins = with pkgs.vimPlugins; [
          base16-nvim
          tabout-nvim
        ];

        extraPackages = with pkgs; [
          fd
          ripgrep

          # NiX
          nixfmt
        ];

        plugins = {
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

          mini-pairs.enable = true;
          mini-ai = {
            enable = true;
            settings = {
              n_lines = 150;
            };
          };
          mini-surround = {
            enable = true;
            settings = {
              n_lines = 150;
            };
          };

          tmux-navigator.enable = true;

          render-markdown.enable = true;

          oil = {
            enable = true;
            settings.view_options.show_hidden = true;
          };

          lsp = {
            enable = true;
            servers = {
              zls = {
                enable = true;
                package = null;
              };
              clangd = {
                enable = true;
                package = null;
              };
              basedpyright = {
                enable = true;
                package = null;
              };
              ruff = {
                enable = true;
                package = null;
              };
              tinymist = {
                enable = true;
                package = null;
                settings.formatterMode = "typstyle";
              };
              nixd = {
                enable = true;
                settings = {
                  formatting.command = [ "nixfmt" ];
                  nixpkgs.expr = ''
                    let flake = builtins.getFlake "path:${flakePath}";
                    in flake.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}
                  '';
                  options = {
                    nixos.expr = ''
                      (builtins.getFlake "path:${flakePath}").nixosConfigurations.${osConfig.networking.hostName}.options
                    '';
                    "home-manager".expr = ''
                      (builtins.getFlake "path:${flakePath}").nixosConfigurations.${osConfig.networking.hostName}.options.home-manager.users.type.getSubOptions []
                    '';
                    "flake-modules".expr = ''
                      let
                        f = builtins.getFlake "path:${flakePath}";
                        opts = f.nixosConfigurations.${osConfig.networking.hostName}.options;
                        hm = opts.home-manager.users.type.getSubOptions [ ];
                        fp = f.inputs.flake-parts.lib.evalFlakeModule
                          { inputs = f.inputs // { self = f; }; }
                          (f.inputs.import-tree (f + "/modules"));
                        hostOpts = fp.options.local.hosts.type.getSubOptions [ ];
                      in
                      {
                        local = {
                          modules = builtins.mapAttrs (_: _: { home = hm; system = opts; }) fp.config.local.modules;
                          profiles = builtins.mapAttrs (_: _: opts) fp.config.local.profiles;
                          hardware = builtins.mapAttrs (_: _: opts) fp.config.local.hardware;
                          hosts = builtins.mapAttrs (_: _: hostOpts) fp.config.local.hosts;
                        };
                      }
                    '';
                  };
                };
              };
            };
          };
        };

        globals = {
          mapleader = " ";
          maplocalleader = " ";
        };

        keymaps =
          let
            o = {
              noremap = true;
              silent = true;
            };
          in
          [
            {
              mode = "n";
              key = "<leader>e";
              action = ":Oil<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>h";
              action = ":let @/ = ''<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>p";
              action = ''"0p'';
              options = o;
            }
            {
              mode = "n";
              key = "<leader>bd";
              action = ":bdelete<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>sc";
              action = ":setlocal spell!<CR>";
              options = o;
            }
            {
              mode = "v";
              key = "p";
              action = ''"_dP'';
              options = o;
            }
            {
              mode = "v";
              key = "<";
              action = "<gv";
              options = o;
            }
            {
              mode = "v";
              key = ">";
              action = ">gv";
              options = o;
            }
            {
              mode = "v";
              key = "=";
              action = "=gv";
              options = o;
            }
            {
              mode = "n";
              key = "<C-q>";
              action = ":q!<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "x";
              action = ''"_x'';
              options = o;
            }
            {
              mode = "n";
              key = "<C-d>";
              action = "<C-d>zz";
              options = o;
            }
            {
              mode = "n";
              key = "<C-u>";
              action = "<C-u>zz";
              options = o;
            }
            {
              mode = "n";
              key = "n";
              action = "nzzzv";
              options = o;
            }
            {
              mode = "n";
              key = "N";
              action = "Nzzzv";
              options = o;
            }
            {
              mode = "n";
              key = "<M-j>";
              action = ":m .+1<CR>==";
              options = o;
            }
            {
              mode = "n";
              key = "<M-k>";
              action = ":m .-2<CR>==";
              options = o;
            }
            {
              mode = "v";
              key = "<M-j>";
              action = ":m '>+1<CR>gv=gv";
              options = o;
            }
            {
              mode = "v";
              key = "<M-k>";
              action = ":m '<-2<CR>gv=gv";
              options = o;
            }

            {
              mode = "n";
              key = "<C-w>l";
              action = "<C-w><";
              options = o;
            }
            {
              mode = "n";
              key = "<C-w>h";
              action = "<C-w>>";
              options = o;
            }
            {
              mode = "n";
              key = "<C-w>k";
              action = "<C-w>+";
              options = o;
            }
            {
              mode = "n";
              key = "<C-w>j";
              action = "<C-w>-";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>wc";
              action = ":close<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>ws";
              action = ":split<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>wv";
              action = ":vsplit<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<C-h>";
              action = ":wincmd h<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<C-j>";
              action = ":wincmd j<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<C-k>";
              action = ":wincmd k<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<C-l>";
              action = ":wincmd l<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>f";
              action = ":lua vim.lsp.buf.format({ async = true })<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>o";
              action = ":lua vim.diagnostic.open_float()<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>lq";
              action = ":lua vim.diagnostic.setloclist()<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>gb";
              action = ":Gitsigns blame_line<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>gt";
              action = ":Gitsigns toggle_current_line_blame<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>gh";
              action = ":Gitsigns preview_hunk_inline<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>gp";
              action = ":Gitsigns preview_hunk<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>gd";
              action = ":Gitsigns diffthis<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>T";
              action = ":Telescope<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tf";
              action = ":Telescope find_files<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tg";
              action = ":Telescope git_files<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>ts";
              action = ":Telescope grep_string<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tl";
              action = ":Telescope live_grep<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tb";
              action = ":Telescope buffers<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tu";
              action = ":Telescope oldfiles<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tc";
              action = ":Telescope commands<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>th";
              action = ":Telescope command_history<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tp";
              action = ":Telescope quickfix<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tq";
              action = ":Telescope loclist<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tj";
              action = ":Telescope jumplist<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>ta";
              action = ":Telescope current_buffer_fuzzy_find<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tr";
              action = ":Telescope lsp_references<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tz";
              action = ":Telescope lsp_incoming_calls<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>to";
              action = ":Telescope lsp_outgoing_calls<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tw";
              action = ":Telescope lsp_document_symbols<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>te";
              action = ":Telescope diagnostics<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>ti";
              action = ":Telescope lsp_implementations<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>td";
              action = ":Telescope lsp_definitions<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>tt";
              action = ":Telescope lsp_type_definitions<CR>";
              options = o;
            }
          ];

        opts = {
          number = true;
          relativenumber = true;
          cursorline = true;
          wrap = false;
          linebreak = true;
          scrolloff = 15;
          sidescrolloff = 15;
          tabstop = 2;
          shiftwidth = 2;
          softtabstop = 2;
          expandtab = true;
          smartindent = true;
          autoindent = true;
          foldmethod = "indent";
          foldlevel = 99;
          foldcolumn = "1";
          ignorecase = true;
          smartcase = true;
          hlsearch = false;
          incsearch = true;
          termguicolors = true;
          signcolumn = "yes:1";
          cmdheight = 0;
          completeopt = "menu,menuone,noselect,popup";
          wildmode = "noselect:lastused,full";
          wildoptions = "pum,fuzzy,tagfile";
          showcmd = true;
          showmode = false;
          splitbelow = true;
          splitright = true;
          ruler = false;
          backup = false;
          writebackup = false;
          autoread = true;
          undofile = true;
          laststatus = 3;
          encoding = "utf-8";
          fileencoding = "utf-8";
          fileformats = "unix,dos";
          clipboard = "unnamedplus";
          mouse = "a";
          title = false;
          list = false;
          shada = "'100,f1,/0";
          viewoptions = "folds,cursor";
          spelllang = "en_us";
          nrformats = [
            "bin"
            "hex"
            "alpha"
          ];
          winborder = "rounded";
          pumborder = "rounded";
          fillchars = {
            eob = " ";
            fold = " ";
            foldopen = "";
            foldclose = "";
            foldsep = " ";
            foldinner = " ";
          };
          exrc = true;
        };

        extraConfigLua = /* lua */ ''
          require("vim._core.ui2").enable({})

          vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
              local client = vim.lsp.get_client_by_id(args.data.client_id)

              if client and client:supports_method("textDocument/inlayHint") then
                vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
              end
            end,
          })

          vim.api.nvim_set_hl(0, "LspInlayHint", { link = "Comment" })
          vim.api.nvim_set_hl(0, "LspReferenceText",  { link = "Special" })
          vim.api.nvim_set_hl(0, "LspReferenceRead",  { link = "Special" })
          vim.api.nvim_set_hl(0, "LspReferenceWrite", { link = "WarningMsg" })

          local kind_icons = {
            Text = "󰉿",
            Method = "m",
            Function = "󰊕",
            Constructor = "",
            Field = "",
            Variable = "󰆧",
            Class = "󰌗",
            Interface = "",
            Module = "",
            Property = "",
            Unit = "",
            Value = "󰎠",
            Enum = "",
            Keyword = "󰌋",
            Snippet = "",
            Color = "󰏘",
            File = "󰈙",
            Reference = "",
            Folder = "󰉋",
            EnumMember = "",
            Constant = "󰇽",
            Struct = "",
            Event = "",
            Operator = "󰆕",
            TypeParameter = "󰊄",
          }

          vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
              local client = vim.lsp.get_client_by_id(args.data.client_id)

              if client and client:supports_method("textDocument/completion") then
                local chars = client.server_capabilities.completionProvider.triggerCharacters or {}
                for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
                  table.insert(chars, c)
                end
                client.server_capabilities.completionProvider.triggerCharacters = chars

                vim.lsp.completion.enable(true, client.id, args.buf, {
                  autotrigger = true,
                  convert = function(item)
                    local kind = vim.lsp.protocol.CompletionItemKind[item.kind]
                    return { kind = kind_icons[kind] or kind }
                  end,
                })
              end
            end,
          })


          local opts = { noremap = true, silent = true }
          local map  = vim.keymap.set

          map("n", "[c", function() vim.fn.search([[^\s*\(//\|#\|--\|\/\*\|;\|#|\)]], "bW") end, opts)
          map("n", "]c", function() vim.fn.search([[^\s*\(//\|#\|--\|\/\*\|;\|#|\)]], "W")  end, opts)

          local todo_tags = {
            { key = "t", tag = "TODO"  },
            { key = "f", tag = "FIXME" },
            { key = "e", tag = "ERROR" },
            { key = "h", tag = "HACK"  },
            { key = "n", tag = "NOTE"  },
          }
          for _, item in ipairs(todo_tags) do
            map("n", "[n" .. item.key, function() vim.fn.search([[\<]] .. item.tag .. [[\>]], "bW") end, opts)
            map("n", "]n" .. item.key, function() vim.fn.search([[\<]] .. item.tag .. [[\>]], "W")  end, opts)
          end

          require("tabout").setup({
            tabkey = "",
            backwards_tabkey = "",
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

          map("i", "<Tab>", function()
            if vim.fn.pumvisible() == 1 then
              if vim.fn.complete_info({ "selected" }).selected == -1 then return "<C-n><C-y>" end
              return "<C-y>"
            end
            if vim.snippet.active({ direction = 1 }) then return "<Cmd>lua vim.snippet.jump(1)<CR>" end
            return "<Plug>(Tabout)"
          end, { expr = true, silent = true })

          map("i", "<S-Tab>", function()
            if vim.snippet.active({ direction = -1 }) then return "<Cmd>lua vim.snippet.jump(-1)<CR>" end
            return "<Plug>(TaboutBack)"
          end, { expr = true, silent = true })

          vim.opt.shell = vim.env.SHELL or "/bin/sh"
          vim.opt.bomb  = false
          vim.opt.shortmess:append("c")
          vim.opt.path:append("**")

          vim.diagnostic.config({
            virtual_text     = { prefix = "", spacing = 4 },
            update_in_insert = true,
            severity_sort    = true,
            float = { border = "rounded", source = true, header = "", prefix = "" },
            signs = {
              text = {
                [vim.diagnostic.severity.ERROR] = "",
                [vim.diagnostic.severity.WARN]  = "",
                [vim.diagnostic.severity.INFO]  = "",
                [vim.diagnostic.severity.HINT]  = "",
              },
              numhl = {
                [vim.diagnostic.severity.ERROR] = "DiagnosticErrorNum",
                [vim.diagnostic.severity.WARN]  = "DiagnosticWarnNum",
                [vim.diagnostic.severity.INFO]  = "DiagnosticInfoNum",
                [vim.diagnostic.severity.HINT]  = "DiagnosticHintNum",
              },
              linehl = {
                [vim.diagnostic.severity.ERROR] = "DiagnosticErrorLine",
                [vim.diagnostic.severity.WARN]  = "DiagnosticWarnLine",
                [vim.diagnostic.severity.INFO]  = "DiagnosticInfoLine",
                [vim.diagnostic.severity.HINT]  = "DiagnosticHintLine",
              },
            },
          })

          local augroup = vim.api.nvim_create_augroup("UserConfig", {})

          -- command-line autocompletion
          vim.api.nvim_create_autocmd("CmdlineChanged", {
            group    = augroup,
            pattern  = { ":", "/", "?" },
            callback = function() vim.fn.wildtrigger() end,
          })

          -- highlight yanked text
          vim.api.nvim_create_autocmd("TextYankPost", {
            group    = augroup,
            callback = function() vim.highlight.on_yank() end,
          })

          -- resize buffers on window resize
          vim.api.nvim_create_autocmd("VimResized", {
            group    = augroup,
            callback = function() vim.cmd("tabdo wincmd =") end,
          })

          -- make directories when creating new files
          vim.api.nvim_create_autocmd("BufWritePre", {
            group    = augroup,
            callback = function()
              local dir = vim.fn.expand("<afile>:p:h")
              if vim.fn.isdirectory(dir) == 0 then vim.fn.mkdir(dir, "p") end
            end,
          })

           -- Return to last edit position when opening files
          vim.api.nvim_create_autocmd("BufReadPost", {
            group = augroup,
            callback = function()
              local mark = vim.api.nvim_buf_get_mark(0, '"')
              local lcount = vim.api.nvim_buf_line_count(0)
              local line = mark[1]
              local ft = vim.bo.filetype
              if line > 0 and line <= lcount
                and vim.fn.index({ "commit", "gitrebase", "xxd" }, ft) == -1
                and not vim.o.diff then
                pcall(vim.api.nvim_win_set_cursor, 0, mark)
              end
            end,
          })     

          -- Formating for text, markdown, and commits
          vim.api.nvim_create_autocmd("FileType", {
            group   = augroup,
            pattern = { "markdown", "typst", "text", "gitcommit" },
            callback = function()
              vim.opt_local.wrap      = true
              vim.opt_local.linebreak = true
              vim.opt_local.spell     = true
            end,
          })

          require("matugen").setup()
          local base16 = require("base16-colorscheme")
          local colors = base16.colors

          vim.api.nvim_set_hl(0, "StatusLineBold",     { fg = colors.base05, bold = true })
          vim.api.nvim_set_hl(0, "StatusLineMode",     { fg = colors.base0C, bold = true })
          vim.api.nvim_set_hl(0, "StatusLineFile",     { fg = colors.base05 })
          vim.api.nvim_set_hl(0, "StatusLineGit",      { fg = colors.base0D })
          vim.api.nvim_set_hl(0, "StatusLineError",    { fg = colors.base08 })
          vim.api.nvim_set_hl(0, "StatusLineWarn",     { fg = colors.base0A })
          vim.api.nvim_set_hl(0, "StatusLineSearch",   { fg = colors.base0B })
          vim.api.nvim_set_hl(0, "StatusLineSize",     { fg = colors.base03 })
          vim.api.nvim_set_hl(0, "StatusLineEnc",      { fg = colors.base03 })
          vim.api.nvim_set_hl(0, "StatusLineBuf",      { fg = colors.base0E })
          vim.api.nvim_set_hl(0, "StatusLineModified", { fg = colors.base0A })
          vim.api.nvim_set_hl(0, "StatusLineRO",       { fg = colors.base08 })

          local function git_branch()
            local head = vim.b.gitsigns_head or ""
            if head == "" then return "" end
            local status_dict = vim.b.gitsigns_status_dict
            local repo = (status_dict and status_dict.root)
              and vim.fn.fnamemodify(status_dict.root, ":t")
            return "\u{f101} " .. repo .. " \u{e725} " .. head
          end

          local function file_type()
            local icons = {
              lua = "\u{e620} ", python = "\u{e73c} ", javascript = "\u{e74e} ",
              typescript = "\u{e628} ", javascriptreact = "\u{e7ba} ",
              typescriptreact = "\u{e7ba} ", html = "\u{e736} ", css = "\u{e749} ",
              scss = "\u{e749} ", json = "\u{e60b} ", conf = "\u{e615} ",
              markdown = "\u{e73e} ", typst = "\u{f37f} ", pdf = "\u{f1c1} ",
              vim = "\u{e62b} ", sh = "\u{f489} ", bash = "\u{ebca} ",
              zsh = "\u{f489} ", nu = "\u{f054} ", rust = "\u{e7a8} ",
              go = "\u{e65e} ", c = "\u{e61e} ", cpp = "\u{e61d} ",
              zig = "\u{e6a9} ", java = "\u{e738} ", php = "\u{e73d} ",
              ruby = "\u{e739} ", racket = "\u{e6b1} ", scheme = "\u{e6b1} ",
              lisp = "\u{e6b1} ", swift = "\u{e699} ", kotlin = "\u{e634} ",
              dart = "\u{e798} ", elixir = "\u{e7cd} ", haskell = "\u{e777} ",
              sql = "\u{e706} ", yaml = "\u{e8eb} ", toml = "\u{e6b2} ",
              xml = "\u{f05c} ", kdl = "\u{ebe5} ", dockerfile = "\u{f308} ",
              gitcommit = "\u{e702} ", gitconfig = "\u{f1d3} ",
              sshconfig = "\u{e8b1} ", vue = "\u{e6a0} ", svelte = "\u{e697} ",
              astro = "\u{e735} ", text = "\u{f0219} ", help = "\u{f0ba5} ",
              nix = "\u{f1105} ",
            }
            local ft = vim.bo.filetype
            if ft == "" then return "\u{f09a8} " end
            return icons[ft] or ""
          end

          local function buffer_count()
            local bufs    = vim.fn.getbufinfo({ buflisted = 1 })
            local total   = #bufs
            if total <= 1 then return "" end
            local current = vim.fn.bufnr('%')
            for i, buf in ipairs(bufs) do
              if buf.bufnr == current then
                return "[" .. i .. "/" .. total .. "]"
              end
            end
            return ""
          end

          local function diagnostics()
            local counts = vim.diagnostic.count(0)
            local e = counts[vim.diagnostic.severity.ERROR] or 0
            local w = counts[vim.diagnostic.severity.WARN]  or 0
            local parts = {}
            if e > 0 then table.insert(parts, "%#StatusLineError#" .. e .. "%#StatusLine#") end
            if e > 0 or w > 0 then table.insert(parts, "%#StatusLine# \u{e0b9}~\u{e0bf} %#StatusLine#") end
            if w > 0 then table.insert(parts, "%#StatusLineWarn#" .. w .. " %#StatusLine#") end
            return table.concat(parts)
          end

          local function search_count()
            local ok, result = pcall(vim.fn.searchcount, { maxcount = 999 })
            if not ok or not result or not result.total or not result.current then return "" end
            if result.total == 0 then return "" end
            return " \u{f002} " .. result.current .. "/" .. result.total .. " "
          end

          local function macro_recording()
            local reg = vim.fn.reg_recording()
            if reg == "" then return "" end
            return "\u{eab5}@" .. reg .. "\u{eab6} "
          end

          _G.git_branch      = git_branch
          _G.file_type       = file_type
          _G.diagnostics     = diagnostics
          _G.buffer_count    = buffer_count
          _G.search_count    = search_count
          _G.macro_recording = macro_recording

          local active_statusline = table.concat {
            " ",
            "%#StatusLineError#",    "%{v:lua.macro_recording()}",
            "%#StatusLineFile#",     "%{v:lua.file_type()}",
                                     "%{&buftype=='nofile'?''':fnamemodify(expand('%'),':~:.')} ",
            "%#StatusLineModified#", "%{&modified?'\u{ea71} ':'''}",
            "%#StatusLineRO#",       "%{(&readonly||!&modifiable)?'\u{f023}':'''}",
            "%#StatusLine#",         "%{&buftype=='help'?'\u{f02d6}':'''}",
            "%#StatusLineGit#",      "%{v:lua.git_branch()}",
            "%#StatusLine#",         "%=",
            "%#StatusLineSearch#",   "%{v:lua.search_count()}",
            "%{%v:lua.diagnostics()%}",
            "%#StatusLineBuf#",      "%{v:lua.buffer_count()} ",
            "%#StatusLine#",
          }

          local inactive_statusline =
            "  %f %h%m%r \u{e0b1} %{v:lua.file_type()} %=  %l:%c   %P "

          vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
            callback = function() vim.opt_local.statusline = active_statusline end,
          })
          vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
            callback = function() vim.opt_local.statusline = inactive_statusline end,
          })
          vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
            callback = function() vim.cmd("redrawstatus") end,
          })
          local function clear_bg()
            local base16 = require("base16-colorscheme").colors
            local transparent_bgs = {
              [base16.base00] = true,
              [base16.base01] = true,
            }

            local all = vim.api.nvim_get_hl(0, {})
            for group, attrs in pairs(all) do
              if attrs.bg and not attrs.link then
                local hex = string.format("#%06x", attrs.bg)
                if transparent_bgs[hex] then
                  attrs.bg = nil
                  vim.api.nvim_set_hl(0, group, attrs)
                end
              end
            end
            for _, group in ipairs({ "StatusLine", "StatusLineNC" }) do
              local attrs = vim.api.nvim_get_hl(0, { name = group, link = false })
              attrs.bg = nil
              vim.api.nvim_set_hl(0, group, attrs)
            end
          end
          vim.api.nvim_create_autocmd("VimEnter", { callback = clear_bg })

          if _G.__statusline_signal then
            _G.__statusline_signal:stop()
            _G.__statusline_signal:close()
          end

          local signal = vim.uv.new_signal()
          _G.__statusline_signal = signal
          signal:start(
            "sigusr1",
            vim.schedule_wrap(function()
              vim.defer_fn(clear_bg, 50)
            end)
          )
        '';

        extraFiles = {
          "ftplugin/typst.lua".text = ''
            require("mini.pairs").map_buf(0, "i", "$", { action = "closeopen", pair = "$$" })
          '';
          "ftplugin/zig.lua".text = ''
            require("mini.pairs").map_buf(0, "i", "|", { action = "closeopen", pair = "||" })
          '';
        };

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
