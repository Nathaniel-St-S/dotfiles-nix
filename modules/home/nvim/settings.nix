{ ... }:
{
  flake.modules.homeManager.nvim = {
    programs.nixvim = {

      globals = {
        mapleader = " ";
        maplocalleader = " ";
      };

      opts = {
        # Line display
        number = true;
        relativenumber = true;
        cursorline = true;
        wrap = false;
        linebreak = true;
        scrolloff = 99;
        sidescrolloff = 15;

        # Indentation
        tabstop = 2;
        shiftwidth = 2;
        softtabstop = 2;
        expandtab = true;
        smartindent = true;
        autoindent = true;

        # Folds
        foldmethod = "manual";
        foldlevel = 0;

        # Search
        ignorecase = true;
        smartcase = true;
        hlsearch = false;
        incsearch = true;

        # Visual
        termguicolors = true;
        signcolumn = "yes:1";
        cmdheight = 0;
        completeopt = "menu,menuone,noselect";
        showcmd = true;
        showmode = false;
        splitbelow = true;
        splitright = true;
        ruler = false;

        # Files
        backup = false;
        writebackup = false;
        autoread = true;
        undofile = true;
        laststatus = 3;

        # Encoding / behaviour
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
        report = 999;
        exrc = true;
      };

      extraConfigLua = /* lua */ ''
        vim.opt.shell    = vim.env.SHELL or "/bin/sh"
        vim.opt.bomb     = false
        vim.opt.iskeyword:append("-")
        vim.opt.path:append("**")

        -- ── Diagnostics ───────────────────────────────────────────────────────
        vim.diagnostic.config({
          virtual_text     = {
            prefix = "", -- Could be '■', '▎', 'x', '●'
            spacing = 4,
          },
          update_in_insert = true,
          severity_sort    = true,
          float = {
            border = "rounded",
            source = true,
            header = "",
            prefix = "",
          },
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

        -- ── Autocommands ──────────────────────────────────────────────────────
        local augroup = vim.api.nvim_create_augroup("UserConfig", {})

        -- Highlight yanked text
        vim.api.nvim_create_autocmd("TextYankPost", {
          group    = augroup,
          callback = function() vim.highlight.on_yank() end,
        })

        -- Auto-resize splits
        vim.api.nvim_create_autocmd("VimResized", {
          group    = augroup,
          callback = function() vim.cmd("tabdo wincmd =") end,
        })

        -- Create parent directories on save
        vim.api.nvim_create_autocmd("BufWritePre", {
          group    = augroup,
          callback = function()
            local dir = vim.fn.expand("<afile>:p:h")
            if vim.fn.isdirectory(dir) == 0 then vim.fn.mkdir(dir, "p") end
          end,
        })

        -- Save view (folds/cursor) on leave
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

        -- Restore view on enter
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

        -- Wrap + spellcheck for prose filetypes
        vim.api.nvim_create_autocmd("FileType", {
          group   = augroup,
          pattern = { "markdown", "typst", "text", "gitcommit" },
          callback = function()
            vim.opt_local.wrap      = true
            vim.opt_local.linebreak = true
            vim.opt_local.spell     = true
          end,
        })

        -- Make $ a pair in typst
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
