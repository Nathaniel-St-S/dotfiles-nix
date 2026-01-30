{ ... }:
{
  flake.modules.nixos.keyd = {
    services.keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          main = {
            capslock = "overload(control, esc)";
            tab = "overload(meta, tab)";
          };
          "shift:S" = {
            space = "delete";
            capslock = "capslock";
          };
          "meta+alt" = {
            r = "command(systemctl reboot)";
            s = "command(systemctl suspend)";
            p = "command(systemctl poweroff)";
          };
        };
      };
    };
  };
}
