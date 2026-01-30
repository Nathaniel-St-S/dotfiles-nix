{ ... }:
{
  flake.modules.nixos.security = {
    # Polkit
    security.polkit.enable = true;

    # :)
    security.sudo.extraConfig = ''
      Defaults insults
    '';
  };
}
