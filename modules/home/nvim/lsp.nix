{ ... }:
{
  flake.homeManagerModules.nvim = {
    programs.nixvim.extraConfigLua = /* lua */ ''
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
    '';
  };
}
