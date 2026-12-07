_: {
  local.modules.nvim.home = {

    programs.nixvim = {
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

      extraConfigLua = /* lua */ ''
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
      '';
    };
  };
}
