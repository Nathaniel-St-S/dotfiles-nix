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
          programs.nixvim.extraConfigLua = /* lua */ ''
            local terminal_state = {
              buf     = nil,
              win     = nil,
              is_open = false,
            }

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
              local height = math.floor(vim.o.lines * 0.8)
              local row    = math.floor((vim.o.lines   - height) / 2)
              local col    = math.floor((vim.o.columns - width)  / 2)

              terminal_state.win = vim.api.nvim_open_win(terminal_state.buf, true, {
                relative = "editor",
                width    = width,
                height   = height,
                row      = row,
                col      = col,
                style    = "minimal",
                border   = "rounded",
              })

              vim.api.nvim_set_hl(0, "FloatingTermNormal", { bg = "none" })
              vim.api.nvim_set_hl(0, "FloatingTermBorder", { bg = "none" })

              local has_terminal = false
              for _, line in ipairs(vim.api.nvim_buf_get_lines(terminal_state.buf, 0, -1, false)) do
                if line ~= "" then has_terminal = true; break end
              end

              if not has_terminal then
                vim.fn.jobstart(vim.o.shell, { term = true })
              end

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

            vim.keymap.set("n", "<leader>k", FloatingTerminal,
              { noremap = true, silent = true, desc = "Toggle floating terminal" })

            vim.keymap.set("t", "<Esc>", function()
              if terminal_state.is_open then
                vim.api.nvim_win_close(terminal_state.win, false)
                terminal_state.is_open = false
              end
            end, { noremap = true, silent = true, desc = "Close floating terminal" })
          '';
        };
    };
}
