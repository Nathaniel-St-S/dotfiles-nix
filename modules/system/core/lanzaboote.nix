_: {
  local.modules.lanzaboote.system =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      imports = with inputs; [ lanzaboote.nixosModules.lanzaboote ];

      environment.systemPackages = with pkgs; [ sbctl ];
      my.persistence.directories = [ "/var/lib/sbctl" ];

      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
      };

    };
}
