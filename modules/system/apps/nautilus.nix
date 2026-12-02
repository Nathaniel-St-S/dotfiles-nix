_: {
  flake.modules.nautilus.system =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [ nautilus ];
      services = {
        # gvfs.enable = true;
        udisks2.enable = true;
        tumbler.enable = true;
      };
      security.polkit.enable = true;
      programs.dconf.enable = true;
    };
}
