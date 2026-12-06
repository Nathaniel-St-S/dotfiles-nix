{
  config,
  options,
  lib,
  ...
}:
let
  user = config.my.username;
in
{
  virtualisation.vmVariant = lib.mkMerge [
    {
      virtualisation = {
        memorySize = 6 * 1024;
        cores = 4;
        diskSize = 20 * 1024;
        qemu.options = [
          "-vga none"
          "-device virtio-vga-gl"
          "-display gtk,gl=on"
        ];
      };

      services.btrbk.instances = lib.mkForce { };
      services.btrfs.autoScrub.enable = lib.mkForce false;

      my.persistence.warnIfDisabled = lib.mkForce false;
      my.boot = {
        kernel = lib.mkForce "default";
        silent = lib.mkForce false;
        plymouth.enable = lib.mkForce false;
      };

      users.users.${user} = {
        hashedPasswordFile = lib.mkForce null;
        initialPassword = "vm";
      };
    }

    (lib.optionalAttrs (options ? preservation) {
      preservation.enable = lib.mkForce false;
      boot.initrd.systemd.services.rollback.enable = lib.mkForce false;
    })
    (lib.optionalAttrs (options ? disko) {
      disko.enableConfig = lib.mkForce false;
    })
  ];
}
