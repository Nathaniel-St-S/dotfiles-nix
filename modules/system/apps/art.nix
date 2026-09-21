_: {
  flake.modules.art.system =
    { pkgs, ... }:
    {
      hardware.opentabletdriver.enable = true;

      environment.systemPackages = with pkgs; [
        krita
        gimp
        drawy
      ];
    };
}
