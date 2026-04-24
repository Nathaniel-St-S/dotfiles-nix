{ ... }:
{
  flake.nixosModules.settings = {
    services.journald.extraConfig = ''
      SystemMaxUse=500M
      MaxRetentionSec=2week
    '';
  };
}
