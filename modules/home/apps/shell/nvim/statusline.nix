_: {
  flake.modules.nvim.home = {
    programs.nixvim.extraConfigLua = /* lua */ ''
      -- local function set_highlights()
      --   local ok, pywal = pcall(require, "pywal16.core")
      --   local colors = ok and pywal.get_colors() or {
      --     foreground = "#f8f8f2", color1 = "#ff5555", color2 = "#50fa7b",
      --     color3 = "#ffb86c",    color4 = "#8be9fd", color5 = "#bd93f9",
      --     color6 = "#ff79c6",    color8 = "#6272a4",
      --   }
      --   vim.api.nvim_set_hl(0, "StatusLineBold",     { fg = colors.foreground, bold = true })
      --   vim.api.nvim_set_hl(0, "StatusLineMode",     { fg = colors.color6, bold = true })
      --   vim.api.nvim_set_hl(0, "StatusLineFile",     { fg = colors.foreground })
      --   vim.api.nvim_set_hl(0, "StatusLineGit",      { fg = colors.color4 })
      --   vim.api.nvim_set_hl(0, "StatusLineError",    { fg = colors.color1 })
      --   vim.api.nvim_set_hl(0, "StatusLineWarn",     { fg = colors.color3 })
      --   vim.api.nvim_set_hl(0, "StatusLineSearch",   { fg = colors.color2 })
      --   vim.api.nvim_set_hl(0, "StatusLineSize",     { fg = colors.color8 })
      --   vim.api.nvim_set_hl(0, "StatusLineEnc",      { fg = colors.color8 })
      --   vim.api.nvim_set_hl(0, "StatusLineBuf",      { fg = colors.color5 })
      --   vim.api.nvim_set_hl(0, "StatusLineModified", { fg = colors.color3 })
      --   vim.api.nvim_set_hl(0, "StatusLineRO",       { fg = colors.color1 })
      -- end

      -- vim.api.nvim_create_autocmd("VimEnter",    { callback = set_highlights })
      -- vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })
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
  };
}
