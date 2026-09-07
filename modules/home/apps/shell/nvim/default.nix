{ inputs, ... }:
let
  # pywal16-nvim =
  #   pkgs:
  #   pkgs.vimUtils.buildVimPlugin {
  #     pname = "pywal16.nvim";
  #     version = "main";
  #     src = pkgs.fetchFromGitHub {
  #       owner = "uZer";
  #       repo = "pywal16.nvim";
  #       rev = "main";
  #       hash = "sha256-o5CY9gEWP44y6KshlTY6bX7Tnk3oUlKCB/ks3HXQOj4=";
  #     };
  #     nvimRequireCheck = "pywal16";
  #   };
  tabout-nvim =
    pkgs:
    pkgs.vimUtils.buildVimPlugin {
      pname = "tabout.nvim";
      version = "master";
      src = pkgs.fetchFromGitHub {
        owner = "abecodes";
        repo = "tabout.nvim";
        rev = "master";
        hash = "sha256-5T/nefCPCR2K1vySTG0vzh5+6weHinBLahPBL37+VtY=";
      };
      nvimRequireCheck = "tabout";
    };
in
{
  flake.modules.nvim.home =
    {
      pkgs,
      osConfig,
      flakePath,
      ...
    }:
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];

      my.persistence.directories = [
        ".local/share/nvim"
        ".local/state/nvim"
      ];

      programs.nixvim = {
        enable = true;
        # don't need it, and somehow it's broken???
        enableMan = false;
        /*
          they say they have their own version of packages they test on,
          and to not follow nixpkgs, but their shit breaks more than nixpkgs.
          just rage baiting at this point
        */
        nixpkgs.source = inputs.nixpkgs;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
        vimdiffAlias = true;

        extraPlugins = with pkgs.vimPlugins; [
          # (pywal16-nvim pkgs)
          base16-nvim
          (tabout-nvim pkgs)
          plenary-nvim
        ];

        extraPackages = with pkgs; [
          fd
          ripgrep

          # NiX
          nixfmt
          nixfmt-tree
          statix

          # C
          clang-tools
          cppcheck

          # Zig
          zls

          # Lua
          # stylua
          # luajitPackages.luacheck

          # Bash/ZSH
          shellcheck
          shfmt

          # Rust
          # rustfmt
          ruff

          # Python
          basedpyright

          #Typse
          typstyle

          # Web
          # taplo
          # elmPackages.elm-format
          # prettier
          markdownlint-cli

          # Go
          # gofumpt
        ];

        plugins.lsp.servers.nixd.settings.nixd = {
          formatting.command = [ "nixfmt" ];
          nixpkgs.expr = ''
            let flake = builtins.getFlake "path:${flakePath}";
            in flake.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}
          '';
          options = {
            nixos."expr" = ''
              (builtins.getFlake "path:${flakePath}").nixosConfigurations.${osConfig.networking.hostName}.options
            '';
            "home-manager"."expr" = ''
              (builtins.getFlake "path:${flakePath}").nixosConfigurations.${osConfig.networking.hostName}.options.home-manager.users.type.getSubOptions []
            '';
          };
        };

        extraConfigLua = /* lua */ ''
          require("vim._core.ui2").enable({})
        '';
      };
    };
}
