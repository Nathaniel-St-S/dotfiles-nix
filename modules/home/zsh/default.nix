{ ... }:
{
  flake.modules.nixos.zsh = {
    programs.zsh = {
      enable = true;
      shellInit = ''
        export ZDOTDIR="$HOME/.config/zsh"
      '';
    };
  };

  flake.modules.homeManager.zsh =
    { config, ... }:
    {
      home.sessionVariables.ZDOTDIR = "$HOME/.config/zsh";

      programs.zsh = {
        enable = true;
        enableCompletion = true;
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        dotDir = "${config.xdg.configHome}/zsh";
      };
    };
}
