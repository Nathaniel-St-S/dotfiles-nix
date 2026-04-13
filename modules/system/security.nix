{ ... }:
{
  flake.nixosModules.security = {
    security.polkit.enable = true;

    security.sudo.extraConfig = ''
      Defaults insults
    '';
  };
}
