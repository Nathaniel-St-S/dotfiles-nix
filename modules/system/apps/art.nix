_: {
  flake.modules.art.system =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        krita
        gimp
        drawy
      ];
    };
}
