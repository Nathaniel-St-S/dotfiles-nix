_: {
  flake.modules.niri.home = {
    xdg.configFile."niri/outputs.kdl".text = /* kdl */ ''
      output "Dell Inc. DELL P2425H CHW6Q44" {
        scale 1
        position x=3456 y=0
      }

      output "eDP-1" {
        scale 1.25
        position x=1920 y=0
      }

      output "Dell Inc. DELL P2425HE HMVR004" {
        scale 1
        position x=0 y=0
      }
    '';
  };
}
