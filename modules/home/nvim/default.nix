{ inputs, ... }:
let
  pywal16-nvim =
    pkgs:
    pkgs.vimUtils.buildVimPlugin {
      pname = "pywal16.nvim";
      version = "main";
      src = pkgs.fetchFromGitHub {
        owner = "uZer";
        repo = "pywal16.nvim";
        rev = "main";
        hash = "sha256-Ygwne8wxwOx2DHAtPwqtW3IkAE2tCZvtlKrqequK5Wg=";
      };
      nvimRequireCheck = "pywal16";
    };
in
{
  flake.homeManagerModules.nvim =
    {
      pkgs,
      osConfig,
      flakePath,
      ...
    }:
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];

      home.persistence."/persist".directories = [
        ".local/share/nvim"
        ".local/state/nvim"
      ];

      programs.nixvim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
        vimdiffAlias = true;

        extraPlugins = with pkgs.vimPlugins; [
          (pywal16-nvim pkgs)
          plenary-nvim
        ];

        extraPackages = with pkgs; [
          clang-tools
          cppcheck
          elmPackages.elm-format
          fd
          gofumpt
          luajitPackages.luacheck
          markdownlint-cli
          nixfmt
          nixfmt-tree
          prettier
          ripgrep
          ruff
          rustfmt
          shellcheck
          shfmt
          statix
          stylua
          taplo
          typstyle
          zig
          zls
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
