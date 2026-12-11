_: {
  local.modules.display-manager.system =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dm = config.my.session.displayManager;
      sddm-theme = pkgs.sddm-astronaut.override { embeddedTheme = "pixel_sakura"; };
    in
    {
      options.my.session.displayManager = lib.mkOption {
        type = lib.types.enum [
          "none"
          "noctalia-greeter"
          "sddm"
          "gdm"
        ];
        default = "none";
        description = "Login manager to run. Defaults to \"none\" (get used to the tty (•̀ᴗ•́ )و )";
      };

      config = lib.mkMerge [
        (lib.mkIf (dm != "none") {
          services.seatd.enable = true;
        })

        (lib.mkIf (dm == "noctalia-greeter") {
          users.groups.greeter.gid = 985;
          users.users.greeter.uid = 992;

          security.polkit.extraConfig = ''
            polkit.addRule(function(action, subject) {
              var allowedUsers = ["${config.my.username}"];
              if (action.id == "org.noctalia.greeter.sync-appearance" &&
                  action.lookup("program") == "${pkgs.noctalia-greeter}/bin/noctalia-greeter-apply-appearance" &&
                  action.lookup("user") == "root" &&
                  subject.local && subject.active &&
                  allowedUsers.indexOf(subject.user) >= 0) {
                return polkit.Result.YES;
              }
            });
          '';

          services = {
            accounts-daemon.enable = true;
            displayManager.noctalia-greeter = {
              enable = true;
              cursorTheme = {
                inherit (config.my.theme.cursor) package name;
              };
              settings = {
                cursor.size = config.my.theme.cursor.size;
                auth.allow_empty_password = true;
                keyboard.layout = "us";
                appearance = {
                  hide_logo = true;
                  scheme_selector_position = "hidden";
                };
              };
            };
          };

          my.persistence.directories = [
            {
              directory = "/var/lib/noctalia-greeter";
              user = "greeter";
              group = "greeter";
              mode = "0750";
            }
            "/var/lib/AccountsService"
          ];
        })

        (lib.mkIf (dm == "sddm") {
          security.pam.services.sddm.enableGnomeKeyring = true;
          services.displayManager.sddm = {
            enable = true;
            wayland.enable = true;
            theme = "sddm-astronaut-theme";
            package = pkgs.kdePackages.sddm;
            extraPackages = [
              sddm-theme
              pkgs.kdePackages.qtmultimedia
            ];
          };
          environment.systemPackages = [
            sddm-theme
            pkgs.kdePackages.qtmultimedia
          ];
        })

        (lib.mkIf (dm == "gdm") {
          services.displayManager.gdm.enable = true;
        })
      ];
    };
}
