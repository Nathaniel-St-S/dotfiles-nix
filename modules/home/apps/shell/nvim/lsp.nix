_: {
  local.modules.nvim.home = {
    programs.nixvim.plugins = {
      lsp = {
        enable = true;
        servers = {
          zls.enable = true;
          nixd.enable = true;
          clangd = {
            enable = true;
            package = null;
          };
          basedpyright = {
            enable = true;
            package = null;
          };
          ruff = {
            enable = true;
            package = null;
          };
          tinymist = {
            enable = true;
            package = null;
            settings.formatterMode = "typstyle";
          };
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

      local kind_icons = {
        Text = "󰉿",
        Method = "m",
        Function = "󰊕",
        Constructor = "",
        Field = "",
        Variable = "󰆧",
        Class = "󰌗",
        Interface = "",
        Module = "",
        Property = "",
        Unit = "",
        Value = "󰎠",
        Enum = "",
        Keyword = "󰌋",
        Snippet = "",
        Color = "󰏘",
        File = "󰈙",
        Reference = "",
        Folder = "󰉋",
        EnumMember = "",
        Constant = "󰇽",
        Struct = "",
        Event = "",
        Operator = "󰆕",
        TypeParameter = "󰊄",
      }

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)

          if client and client:supports_method("textDocument/completion") then
            local chars = client.server_capabilities.completionProvider.triggerCharacters or {}
            for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
              table.insert(chars, c)
            end
            client.server_capabilities.completionProvider.triggerCharacters = chars

            vim.lsp.completion.enable(true, client.id, args.buf, {
              autotrigger = true,
              convert = function(item)
                local kind = vim.lsp.protocol.CompletionItemKind[item.kind]
                return { kind = kind_icons[kind] or kind }
              end,
            })
          end
        end,
      })
    '';
  };
}
