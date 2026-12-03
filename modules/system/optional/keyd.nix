_: {
  flake.modules.keyd.system = {
    services.keyd = {
      enable = true;
      keyboards.default = {
        ids = [
          "*"
          "-0000:0000"
          "-0000:0006"
        ];
        settings = {
          main = {
            capslock = "overload(control, esc)";
            tab = "overload(meta, tab)";
            f9 = "toggle(normal)";
            esc = "grave";
          };
          normal = {
            capslock = "capslock";
            tab = "tab";
            esc = "esc";
          };
          "shift:S" = {
            capslock = "capslock";
            esc = "~";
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
