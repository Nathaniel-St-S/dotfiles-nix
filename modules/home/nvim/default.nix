{ ... }:
{
  flake.modules.homeManager.nvim =
    { pkgs, ... }:
    let
      pywal16-nvim = pkgs.vimUtils.buildVimPlugin {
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
      programs.nixvim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
        vimdiffAlias = true;

        extraPlugins = with pkgs.vimPlugins; [
          pywal16-nvim
          plenary-nvim
        ];

        extraPackages = with pkgs; [
          ripgrep
          fd
        ];
      };
    };
}
