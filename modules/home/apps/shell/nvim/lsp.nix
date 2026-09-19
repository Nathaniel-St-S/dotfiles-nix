_: {
  flake.modules.nvim.home = {
    programs.nixvim.plugins = {
      lsp = {
        enable = true;
        servers = {
          zls.enable = true;
          nixd.enable = true;
          bashls.enable = true;
          # just.enable = true;
          clangd.enable = true;
          basedpyright.enable = true;
          tinymist.enable = true;
          marksman.enable = true;
          # lua_ls.enable = true;
          # cssls.enable = true;
          # emmet_language_server.enable = true;
          # html.enable = true;
          # jsonls.enable = true;
          # ts_ls.enable = true;
          # eslint.enable = true;
          # elmls.enable = true;
          # gopls.enable = true;
          # rust_analyzer = {
          #   enable = true;
          #   installCargo = true;
          #   installRustc = true;
          # };
          # clojure_lsp.enable = true;
          # jdtls.enable = true;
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
          # lua = [ "stylua" ];
          # json = [ "prettier" ];
          # yaml = [ "prettier" ];
          # html = [ "prettier" ];
          # css = [ "prettier" ];
          # scss = [ "prettier" ];
          # javascript = [ "prettier" ];
          # typescript = [ "prettier" ];
          # javascriptreact = [ "prettier" ];
          # typescriptreact = [ "prettier" ];
          # markdown = [ "prettier" ];
          # toml = [ "taplo" ];
          # go = [ "gofumpt" ];
          # rust = [ "rustfmt" ];
          # elm = [ "elm_format" ];
          # clojure = [ "cljstyle" ]; # Or zprint
          # java = [ "google-java-format" ];
        };
      };

      lint = {
        enable = true;
        autoInstall.enable = true;
        # autoInstall.enableWarnings = true;
        lintersByFt = {
          c = [ "cppcheck" ];
          nix = [ "statix" ];
          python = [ "ruff" ];
          lua = [ "luacheck" ];
          sh = [ "shellcheck" ];
          bash = [ "shellcheck" ];
          markdown = [ "markdownlint" ];
          # clojure = [ "clj-kondo" ];
          # java = [ "checkstyle" ];
        };
      };

      lazydev = {
        enable = true;
        settings.library = [
          {
            path = "\${3rd}/luv/library";
            words = [ "vim%.uv" ];
          }
          { path = "nixvim"; }
        ];
      };
      # just.enable = true;
      # typst-vim.enable = true;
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
