_: {
  local.modules.carapace.home = {
    programs.carapace = {
      enable = true;
      enableZshIntegration = true;
      enableNushellIntegration = true;
    };
  };
}
