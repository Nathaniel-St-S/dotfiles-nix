{ ... }:
{
  flake.homeManagerModules.dev =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        direnv
        nix-direnv
      ];

      home.persistence."/persist".directories = [ ".local/share/direnv" ];

      programs.direnv = {
        enable = true;
        enableZshIntegration = true;
        enableNushellIntegration = true;
        nix-direnv.enable = true;
      };
    };
}
