{ ... }:
{
  flake.homeManagerModules.zoxide =
    { ... }:
    {
      home.persistence."/persist".directories = [ ".local/share/zoxide" ];
      programs.zoxide = {
        enable = true;
        enableNushellIntegration = true;
        enableZshIntegration = true;
        enableBashIntegration = true;
        options = [ "--cmd cd" ];
      };
    };
}
