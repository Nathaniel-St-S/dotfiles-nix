_: {
  local.modules.nvim.home =
    { pkgs, config, ... }:
    {
      programs.nixvim = {
        plugins = {
          treesitter = {
            enable = true;
            nixvimInjections = true;
            folding.enable = true;
            settings = {
              highlight.enable = true;
              indent.enable = true;
            };
            grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
              nix
              c
              cpp
              zig
              python
              bash
              typst
              markdown
              markdown_inline
              lua
              vim
              vimdoc
              query
              regex
              nu
            ];
          };

          telescope = {
            enable = true;
            settings = {
              defaults.file_ignore_patterns = [
                "^.git/"
              ];
              pickers.find_files = {
                hidden = true;
                no_ignore = true;
              };
              live_grep.additional_args = [ "--hidden" ];
            };
          };

          gitsigns = {
            enable = true;
            settings.on_attach.__raw = ''
              function(_) vim.cmd("redrawstatus") end
            '';
          };

          web-devicons.enable = true;

          mini-indentscope = {
            enable = true;
            settings = {
              symbol = "│";
              options.try_as_border = true;
            };
          };

          mini-pairs.enable = true;
          mini-ai.enable = true;
          mini-surround.enable = true;

          tmux-navigator.enable = true;

          render-markdown.enable = true;

          oil = {
            enable = true;
            settings.view_options.show_hidden = true;
          };
        };

        extraFiles = {
          "ftplugin/typst.lua".text = ''
            require("mini.pairs").map_buf(0, "i", "$", { action = "closeopen", pair = "$$" })
          '';
          "ftplugin/zig.lua".text = ''
            require("mini.pairs").map_buf(0, "i", "|", { action = "closeopen", pair = "||" })
          '';
        };

        extraConfigLua = /* lua */ ''
          require("tabout").setup({
            tabkey = "",
            backwards_tabkey = "",
            act_as_tab = true,
            act_as_shift_tab = false,
            default_tab = "<C-t>",
            default_shift_tab = "<C-d>",
            enable_backwards = true,
            completion = false,
            ignore_beginning = true,
            exclude = {},
            tabouts = {
              { open = "'", close = "'" },
              { open = "|", close = "|" },
              { open = "\"", close = "\"" },
              { open = "`", close = "`" },
              { open = "(", close = ")" },
              { open = "[", close = "]" },
              { open = "{", close = "}" },
            },
          })

          vim.keymap.set("i", "<Tab>", function()
            if vim.fn.pumvisible() == 1 then
              if vim.fn.complete_info({ "selected" }).selected == -1 then return "<C-n><C-y>" end
              return "<C-y>"
            end
            if vim.snippet.active({ direction = 1 }) then return "<Cmd>lua vim.snippet.jump(1)<CR>" end
            return "<Plug>(Tabout)"
          end, { expr = true, silent = true })

          vim.keymap.set("i", "<S-Tab>", function()
            if vim.snippet.active({ direction = -1 }) then return "<Cmd>lua vim.snippet.jump(-1)<CR>" end
            return "<Plug>(TaboutBack)"
          end, { expr = true, silent = true })
        '';

        /*
          automatically fill in the boilerplate for the filetype when you make a brand new one
          ts awesome icl.
        */
        autoGroups.bufTemplate.clear = true;

        autoCmd =
          let
            # The xdg.nix file declares a couple of default templates used for these files
            templatesDir = config.xdg.userDirs.templates or "vim.fn.getenv('XDG_TEMPLATES_DIR')";

            makeTemplateCmd = ext: {
              event = [ "BufNewFile" ];
              pattern = [ "*.${ext}" ];
              group = "bufTemplate";
              callback.__raw = ''
                function()
                  local dir = ${
                    if builtins.isString templatesDir then "'${templatesDir}'" else "vim.fn.getenv('XDG_TEMPLATES_DIR')"
                  }
                  if dir == vim.NIL or dir == "" then dir = vim.fn.expand("~/Templates") end
                  
                  local full_path = string.format("%s/template.${ext}", dir)
                  if vim.fn.filereadable(full_path) == 1 then
                      vim.cmd(string.format("0r %s | $delete _", full_path))
                  end
                end
              '';
            };
          in
          [
            (makeTemplateCmd "typ")
            (makeTemplateCmd "c")
            (makeTemplateCmd "cpp")
            (makeTemplateCmd "clj")
            (makeTemplateCmd "elm")
            (makeTemplateCmd "java")
            (makeTemplateCmd "py")
            (makeTemplateCmd "rs")
            (makeTemplateCmd "zig")
          ];
      };
    };
}
