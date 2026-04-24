{ ... }:
{
  flake.homeManagerModules.hypridle =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        hypridle
        brightnessctl
        libnotify
      ];

      services.hypridle = {
        enable = true;

        settings = {
          general = {
            lock_cmd = "pidof hyprlock || hyprlock";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "niri msg action power-on-monitors";
          };

          listener = [
            {
              timeout = 150;
              on-timeout = "touch /tmp/eww-quiet-brightness && brightnessctl -s set 10";
              on-resume = "touch /tmp/eww-quiet-brightness && brightnessctl -r";
            }

            {
              timeout = 180;
              on-timeout = "niri msg action power-off-monitors";
              on-resume = "niri msg action power-on-monitors && brightnessctl -r";
            }

            {
              timeout = 180;
              on-timeout = "touch /tmp/eww-quiet-brightness && brightnessctl -sd rgb:kbd_backlight set 0";
              on-resume = "touch /tmp/eww-quiet-brightness && brightnessctl -rd rgb:kbd_backlight";
            }

            {
              timeout = 300;
              on-timeout = "loginctl lock-session";
              on-resume = ''notify-send "Welcome back"'';
            }

            {
              timeout = 600;
              on-timeout = "systemctl suspend";
            }
          ];
        };
      };
    };
}
