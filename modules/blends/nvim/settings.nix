{ ... }:
{
  flake.nixosModules.nvim =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      home-manager.users.${username} = {
        programs.nixvim.globals = {
          mapleader = " ";
          maplocalleader = " ";
        };

        programs.nixvim.opts = {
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
          foldmethod = "expr";
          foldlevel = 0;
          ignorecase = true;
          smartcase = true;
          hlsearch = false;
          incsearch = true;
          termguicolors = true;
          signcolumn = "yes:1";
          cmdheight = 0;
          completeopt = "menu,menuone,noselect";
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
        };

        programs.nixvim.extraConfigLua = /* lua */ ''
          vim.opt.shell = vim.env.SHELL or "/bin/sh"
          vim.opt.bomb  = false
          -- vim.opt.iskeyword:append("-")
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

          vim.api.nvim_create_autocmd("TextYankPost", {
            group    = augroup,
            callback = function() vim.highlight.on_yank() end,
          })
          vim.api.nvim_create_autocmd("VimResized", {
            group    = augroup,
            callback = function() vim.cmd("tabdo wincmd =") end,
          })
          vim.api.nvim_create_autocmd("BufWritePre", {
            group    = augroup,
            callback = function()
              local dir = vim.fn.expand("<afile>:p:h")
              if vim.fn.isdirectory(dir) == 0 then vim.fn.mkdir(dir, "p") end
            end,
          })
          vim.api.nvim_create_autocmd("BufWinLeave", {
            pattern  = "*",
            callback = function()
              if vim.bo.buftype == ""
                and vim.fn.expand("%") ~= ""
                and vim.fn.index({ "commit", "gitrebase", "xxd" }, vim.bo.filetype) == -1
                and not vim.o.diff then
                vim.cmd("mkview")
              end
            end,
          })
          vim.api.nvim_create_autocmd("BufWinEnter", {
            pattern  = "*",
            callback = function()
              if vim.bo.buftype == ""
                and vim.fn.expand("%") ~= ""
                and vim.fn.index({ "commit", "gitrebase", "xxd" }, vim.bo.filetype) == -1
                and not vim.o.diff then
                vim.cmd("silent! loadview")
                vim.fn.setreg("/", "")
              end
            end,
          })
          vim.api.nvim_create_autocmd("FileType", {
            group   = augroup,
            pattern = { "markdown", "typst", "text", "gitcommit" },
            callback = function()
              vim.opt_local.wrap      = true
              vim.opt_local.linebreak = true
              vim.opt_local.spell     = true
            end,
          })
          vim.api.nvim_create_autocmd("FileType", {
            pattern  = "typst",
            callback = function()
              vim.keymap.set("i", "$", "$$<Left>", { buffer = true })
            end,
          })
        '';
      };
    };
}
