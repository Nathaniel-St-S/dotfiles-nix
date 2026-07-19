_: {
  flake.modules.batsignal.home = {
    services.batsignal = {
      enable = true;

      extraArgs = [
        "-i" # Ignore missing battery errors

        "-n" # Battery device to use
        "BAT0"

        "-I" # Icon to use when sending notification
        "battery"

        "-e" # Causes notifications to expire

        "-w"
        "20" # Warning at 20%

        "-W" # Send message when warning level reached
        "Battery low. Connect Charger"

        "-c"
        "10" # Critical at 10%

        "-C" # Send message when critical level reached
        "Battery critically low. Connect to charger soon"

        "-d"
        "5" # Danger at 5%

        "-f"
        "97" # Full notification at 90%

        "-F" # Message to send when battery reaches full level
        "Battery full. Unplug to protect battery health"
      ];
    };
  };
}
