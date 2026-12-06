{ inputs, ... }:
{
  local.modules.luciole = {
    system = { pkgs, ... }: {
      xdg.portal.extraPortals = [
        inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
    home =
      { config, lib, ... }:
      {
        imports = [ inputs.luciole.homeModules.default ];

        config = lib.mkIf (config.my.defaults.fileManager == "luciole") {
          programs.luciole = {
            enable = true;
            settings = {
              browser = {
                view_mode = "grid";
                show_hidden = false;
              };
            };
          };

          my.persistence = {
            files = [ ".config/luciole/settings.toml" ];
            directories = [ ".local/share/luciole" ];
          };
        };
      };
  };
}
