{ inputs, ... }:
let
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
  local.modules.nvim.home =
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
        withRuby = false;
        withPython3 = false;
        withPerl = false;
        withNodeJs = false;
        nixpkgs.source = inputs.nixpkgs;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
        vimdiffAlias = true;

        extraPlugins = with pkgs.vimPlugins; [
          base16-nvim
          (tabout-nvim pkgs)
        ];

        extraPackages = with pkgs; [
          fd
          ripgrep

          # NiX
          nixfmt

          # C
          clang-tools

          # Bash/ZSH
          shfmt

          #Python
          ruff

          #Typst
          typstyle
        ];

        plugins.lsp.servers.nixd.settings = {
          formatting.command = [ "nixfmt" ];
          nixpkgs.expr = ''
            let flake = builtins.getFlake "path:${flakePath}";
            in flake.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}
          '';
          options = {
            nixos.expr = ''
              (builtins.getFlake "path:${flakePath}").nixosConfigurations.${osConfig.networking.hostName}.options
            '';
            "home-manager".expr = ''
              (builtins.getFlake "path:${flakePath}").nixosConfigurations.${osConfig.networking.hostName}.options.home-manager.users.type.getSubOptions []
            '';
            "flake-modules".expr = ''
              let
                f = builtins.getFlake "path:${flakePath}";
                opts = f.nixosConfigurations.${osConfig.networking.hostName}.options;
                hm = opts.home-manager.users.type.getSubOptions [ ];
                fp = f.inputs.flake-parts.lib.evalFlakeModule
                  { inputs = f.inputs // { self = f; }; }
                  (f.inputs.import-tree (f + "/modules"));
                hostOpts = fp.options.local.hosts.type.getSubOptions [ ];
              in
              {
                local = {
                  modules = builtins.mapAttrs (_: _: { home = hm; system = opts; }) fp.config.local.modules;
                  profiles = builtins.mapAttrs (_: _: opts) fp.config.local.profiles;
                  hardware = builtins.mapAttrs (_: _: opts) fp.config.local.hardware;
                  hosts = builtins.mapAttrs (_: _: hostOpts) fp.config.local.hosts;
                };
              }
            '';
          };
        };

        extraConfigLua = /* lua */ ''
          require("vim._core.ui2").enable({})
        '';
      };
    };
}
