_: {
  flake.modules.nvim.home = {
    programs.nixvim.plugins = {
      lsp = {
        enable = true;
        servers = {
          zls.enable = true;
          nixd.enable = true;
          bashls.enable = true;
          clangd.enable = true;
          basedpyright.enable = true;
          tinymist.enable = true;
          marksman.enable = true;
        };
      };

      conform-nvim = {
        enable = true;
        settings.formatters_by_ft = {
          nix = [ "nixfmt" ];
          python = [ "ruff_format" ];
          zig = [ "zigfmt" ];
          typst = [ "typstyle" ];
          c = [ "clang_format" ];
          cpp = [ "clang_format" ];
          sh = [ "shfmt" ];
          bash = [ "shfmt" ];
        };
      };

      lint = {
        enable = true;
        autoInstall.enable = true;
        lintersByFt = {
          c = [ "cppcheck" ];
          nix = [ "statix" ];
          python = [ "ruff" ];
          lua = [ "luacheck" ];
          sh = [ "shellcheck-minimal" ];
          bash = [ "shellcheck-minimal" ];
          markdown = [ "markdownlint" ];
        };
      };
    };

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
