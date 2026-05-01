{ ... }:
{
  flake.homeManagerModules.nvim = {
    programs.nixvim.extraConfigLua = /* lua */ ''
      vim.lsp.enable("racket_langserver")

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)

          if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
          end

          -- if client and client:supports_method("textDocument/documentHighlight") then
          --   local group = vim.api.nvim_create_augroup("lsp_highlight_" .. args.buf, { clear = true })
          --   local highlight_timer = vim.uv.new_timer()
          --   local last_word = ""
          --
          --   vim.api.nvim_create_autocmd("CursorHold", {
          --     buffer   = args.buf,
          --     group    = group,
          --     callback = function() vim.lsp.buf.document_highlight() end,
          --   })
          --
          --   vim.api.nvim_create_autocmd("CursorMoved", {
          --     buffer   = args.buf,
          --     group    = group,
          --     callback = function()
          --       local word = vim.fn.expand("<cword>")
          --       if word == last_word then return end
          --       last_word = word
          --       vim.lsp.buf.clear_references()
          --       highlight_timer:stop()
          --       highlight_timer:start(150, 0, vim.schedule_wrap(function()
          --         vim.lsp.buf.document_highlight()
          --       end))
          --     end,
          --   })
          -- end
        end,
      })

      vim.api.nvim_set_hl(0, "LspInlayHint", { link = "Comment" })
      vim.api.nvim_set_hl(0, "LspReferenceText",  { link = "Special" })
      vim.api.nvim_set_hl(0, "LspReferenceRead",  { link = "Special" })
      vim.api.nvim_set_hl(0, "LspReferenceWrite", { link = "WarningMsg" })
    '';
  };
}
