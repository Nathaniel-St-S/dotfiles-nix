_: {
  flake.nixosModules.keyd = {
    services.keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          main = {
            capslock = "overload(control, esc)";
            tab = "overload(meta, tab)";
            f9 = "toggle(gaming)";
          };
          gaming = {
            capslock = "capslock";
            tab = "tab";
          };
          "shift:S" = {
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
