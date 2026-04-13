{ ... }:
{
  flake.nixosModules.zoxide =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      persist.home.directories = [
        ".local/share/zoxide"
      ];

      home-manager.users.${username} =
        { ... }:
        {
          programs.zoxide = {
            enable = true;
            enableNushellIntegration = true;
            enableZshIntegration = true;
            enableBashIntegration = true;
            options = [ "--cmd cd" ];
          };
        };
    };
}
