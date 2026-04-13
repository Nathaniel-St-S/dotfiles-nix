{ ... }:
{
  flake.nixosModules.nvim =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      home-manager.users.${username} = {
        programs.nixvim.keymaps =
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
              mode = [
                "n"
                "v"
                "x"
              ];
              key = ";";
              action = ":";
              options.noremap = true;
            }
            {
              mode = [
                "n"
                "v"
                "x"
              ];
              key = ":";
              action = ";";
              options.noremap = true;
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
              key = "<leader>I";
              action = ":LspInfo<CR>";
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
              key = "<leader>ln";
              action = ":lua vim.diagnostic.goto_next()<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>lp";
              action = ":lua vim.diagnostic.goto_previous()<CR>";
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

            {
              mode = "n";
              key = "<leader>yp";
              action = ":TypstPreview<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>yu";
              action = ":TypstPreviewUpdate<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>ys";
              action = ":TypstPreviewStop<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>yt";
              action = ":TypstPreviewToggle<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>yc";
              action = ":TypstPreviewFollowCursor<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>yn";
              action = ":TypstPreviewNoFollowCursor<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>yf";
              action = ":TypstPreviewFollowCursorToggle<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>yy";
              action = ":TypstPreviewSyncCursor<CR>";
              options = o;
            }

            {
              mode = "n";
              key = "<leader>mp";
              action = ":MarkdownPreview<CR>";
              options = o;
            }
            {
              mode = "n";
              key = "<leader>mps";
              action = ":MarkdownPreviewStop<CR>";
              options = o;
            }

            {
              mode = "n";
              key = "<leader><leader>s";
              action.__raw = ''
                function()
                  require("luasnip.loaders.from_snipmate").load()
                  vim.notify("SnipMate snippets reloaded", vim.log.levels.INFO)
                end
              '';
              options.desc = "Reload LuaSnip snippets";
            }
          ];

        programs.nixvim.extraConfigLua = /* lua */ ''
          local opts = { noremap = true, silent = true }
          local map  = vim.keymap.set

          local function move_lines(dir)
            local start_line = vim.fn.line("v")
            local end_line   = vim.fn.line(".")
            if start_line > end_line then start_line, end_line = end_line, start_line end
            local count = end_line - start_line + 1
            if dir == "down" then
              if end_line >= vim.fn.line("$") then return end
              vim.cmd(start_line .. "," .. end_line .. "m " .. (end_line + 1))
            else
              if start_line <= 1 then return end
              vim.cmd(start_line .. "," .. end_line .. "m " .. (start_line - 2))
            end
            local new_start = start_line + (dir == "down" and 1 or -1)
            local new_end   = new_start + count - 1
            vim.api.nvim_win_set_cursor(0, { new_start, 0 })
            vim.cmd("normal! " .. count .. "==")
            vim.fn.setpos("'<", { 0, new_start, 1, 0 })
            vim.fn.setpos("'>", { 0, new_end,   1, 0 })
            vim.cmd("normal! gv")
          end

          map("v", "<M-j>", function() move_lines("down") end, opts)
          map("v", "<M-k>", function() move_lines("up")   end, opts)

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

          map("n", "<leader>sr", function()
            vim.cmd("w")
            local file_path = vim.fn.expand("%:p")
            vim.cmd("botright split")
            vim.cmd("resize 15")
            vim.cmd("terminal racket")
            vim.cmd([[setlocal bufhidden=wipe]])
            vim.cmd([[setlocal nobuflisted]])
            vim.defer_fn(function()
              local chan = vim.b.terminal_job_id
              if chan then
                vim.fn.chansend(chan, string.format('(enter! (file "%s"))\n', file_path))
              end
            end, 500)
          end, { desc = "Start Racket REPL and enter current file" })

          local terminal_state = { buf = nil, win = nil, is_open = false }

          local function FloatingTerminal()
            if terminal_state.is_open and vim.api.nvim_win_is_valid(terminal_state.win) then
              vim.api.nvim_win_close(terminal_state.win, false)
              terminal_state.is_open = false
              return
            end
            if not terminal_state.buf or not vim.api.nvim_buf_is_valid(terminal_state.buf) then
              terminal_state.buf = vim.api.nvim_create_buf(false, true)
            end
            local width  = math.floor(vim.o.columns * 0.8)
            local height = math.floor(vim.o.lines   * 0.8)
            local row    = math.floor((vim.o.lines   - height) / 2)
            local col    = math.floor((vim.o.columns - width)  / 2)
            terminal_state.win = vim.api.nvim_open_win(terminal_state.buf, true, {
              relative = "editor", width = width, height = height,
              row = row, col = col, style = "minimal", border = "rounded",
            })
            local has_terminal = false
            for _, line in ipairs(vim.api.nvim_buf_get_lines(terminal_state.buf, 0, -1, false)) do
              if line ~= "" then has_terminal = true; break end
            end
            if not has_terminal then vim.fn.termopen(os.getenv("SHELL")) end
            terminal_state.is_open = true
            vim.cmd("startinsert")
            vim.api.nvim_create_autocmd("BufLeave", {
              buffer   = terminal_state.buf,
              once     = true,
              callback = function()
                if terminal_state.is_open and vim.api.nvim_win_is_valid(terminal_state.win) then
                  vim.api.nvim_win_close(terminal_state.win, false)
                  terminal_state.is_open = false
                end
              end,
            })
          end

          map("n", "<leader>k", FloatingTerminal,
            { noremap = true, silent = true, desc = "Toggle floating terminal" })
          map("t", "<Esc>", function()
            if terminal_state.is_open then
              vim.api.nvim_win_close(terminal_state.win, false)
              terminal_state.is_open = false
            end
          end, { noremap = true, silent = true })
        '';
      };
    };
}
