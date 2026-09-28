_: {
  flake.modules.battery-protection.system =
    { pkgs, ... }:
    let
      setThresholds = pkgs.writeShellScript "set-battery-thresholds" ''
        bat=/sys/class/power_supply/BAT0
        [ -w "$bat/charge_control_end_threshold" ]   && echo 90 > "$bat/charge_control_end_threshold"
        [ -w "$bat/charge_control_start_threshold" ] && echo 20 > "$bat/charge_control_start_threshold"
      '';

      onBattery = pkgs.writeShellScript "battery-protection-on-battery" ''
        ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set power-saver
      '';

      onAC = pkgs.writeShellScript "battery-protection-on-ac" ''
        ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced
      '';
    in
    {
      powerManagement = {
        enable = true;
        bootCommands = "${setThresholds}";
        resumeCommands = "${setThresholds}";
        powertop.enable = true;
      };

      services.udev.extraRules = ''
        SUBSYSTEM=="power_supply", ATTR{online}=="0", RUN+="${onBattery}"
        SUBSYSTEM=="power_supply", ATTR{online}=="1", RUN+="${onAC}"
      '';
    };
}
