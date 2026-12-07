_: {
  local.modules.nvim.home = {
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
      nrformats = [ "bin" "hex" "alpha" ];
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

    programs.nixvim.extraConfigLua = /* lua */ ''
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
    '';
  };
}
