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
        hash = "sha256-EXe7xhzAbU5sWcr4KbA6bqDaALM8WmOWTal41tVfP4w=";
      };
      nvimRequireCheck = "pywal16";
    };
in
{
  flake.nixosModules.nvim =
    { config, ... }:
    let
      username = config.my.username;
    in
    {
      persist.home.directories = [
        ".local/share/nvim"
        ".local/state/nvim"
      ];

      home-manager.users.${username} =
        { pkgs, osConfig, ... }:
        {
          imports = [ inputs.nixvim.homeModules.nixvim ];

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
              ripgrep
              fd
            ];

            plugins.lsp.servers.nixd.settings.nixd = {
              formatting.command = [ "nixfmt" ];
              nixpkgs.expr = ''
                let flake = builtins.getFlake "path:/home/${username}/dotfiles";
                in flake.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}
              '';
              options = {
                nixos."expr" = ''
                  (builtins.getFlake "path:/home/${username}/dotfiles").nixosConfigurations.${osConfig.networking.hostName}.options
                '';
                "home-manager"."expr" = ''
                  (builtins.getFlake "path:/home/${username}/dotfiles").nixosConfigurations.${osConfig.networking.hostName}.options.home-manager.users.type.getSubOptions []
                '';
              };
            };

            # Experimental new UI
            extraConfigLua = /* lua */ ''
              require("vim._core.ui2").enable({})
            '';
          };
        };
    };
}
