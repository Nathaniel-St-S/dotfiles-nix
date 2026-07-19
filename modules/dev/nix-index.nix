_: {
  flake.modules.nix-index.home = {
    programs.nix-index-database.comma.enable = true;
    programs.command-not-found.enable = false;
    programs.nix-index = {
      enable = true;
      enableZshIntegration = true;
      enableNushellIntegration = true;
    };
  };
}
