_: {
  flake.modules.dev.home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        direnv
        nix-direnv
      ];

      my.persistence.directories = [ ".local/share/direnv" ];

      programs.direnv = {
        enable = true;
        silent = true;
        enableZshIntegration = true;
        enableNushellIntegration = true;
        nix-direnv.enable = true;
      };
    };
}
