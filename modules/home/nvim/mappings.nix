{ ... }:
{
  flake.homeManagerModules.nvim = {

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
            key = "<leader>dc";
            action = ":lua require('dap').continue()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>ds";
            action = ":lua require('dap').step_over()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>di";
            action = ":lua require('dap').step_into()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>do";
            action = ":lua require('dap').step_out()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>dt";
            action = ":lua require('dap').terminate()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>dr";
            action = ":lua require('dap').repl.open()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>dl";
            action = ":lua require('dap').run_last()<CR>";
            options = o;
          }

          {
            mode = "n";
            key = "<leader>db";
            action = ":lua require('dap').toggle_breakpoint()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>dB";
            action = ":lua require('dap').set_breakpoint(vim.fn.input('Condition: '))<CR>";
            options = o;
          }

          {
            mode = "n";
            key = "<leader>du";
            action = ":lua require('dapui').toggle()<CR>";
            options = o;
          }
          {
            mode = "n";
            key = "<leader>de";
            action = ":lua require('dapui').eval()<CR>";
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

        local dap, dapui = require("dap"), require("dapui")
        dapui.setup()
        dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
        dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
        dap.listeners.before.event_exited["dapui_config"]     = function() dapui.close() end
      '';
    };
  };
}
