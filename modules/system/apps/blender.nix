_: {
  flake.modules.blender.system =
    { pkgs, ... }:
    {
      hardware.graphics.enable = true;

      environment.systemPackages = with pkgs; [
        blender
        pkgsRocm.blender
      ];
    };
}
