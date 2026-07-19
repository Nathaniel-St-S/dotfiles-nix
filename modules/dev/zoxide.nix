_: {
  flake.modules.zoxide.home = {
    my.persistence.directories = [ ".local/share/zoxide" ];
    programs.zoxide = {
      enable = true;
      enableNushellIntegration = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
      options = [ "--cmd cd" ];
    };
  };
}
