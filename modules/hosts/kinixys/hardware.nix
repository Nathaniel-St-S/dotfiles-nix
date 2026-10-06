{ ... }:
{
  flake.hardware.kinixys =
    {
      config,
      lib,
      pkgs,
      modulesPath,
      ...
    }:
    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot.initrd.availableKernelModules = [
        "xhci_pci"
        "thunderbolt"
        "nvme"
        "usb_storage"
        "sd_mod"
        "btrfs"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-intel" ];
      boot.extraModulePackages = [ ];
      boot.kernelParams = [
        "i915.force_probe=!a7a1"
        "xe.force_probe=a7a1"
      ];

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/01609458-0afe-4c33-8b5e-cedaf29e0a8d";
        fsType = "btrfs";
        options = [ "subvol=@" ];
      };
      fileSystems."/nix" = {
        device = "/dev/disk/by-uuid/01609458-0afe-4c33-8b5e-cedaf29e0a8d";
        fsType = "btrfs";
        options = [ "subvol=@nix" ];
      };
      fileSystems."/persist" = {
        device = "/dev/disk/by-uuid/01609458-0afe-4c33-8b5e-cedaf29e0a8d";
        fsType = "btrfs";
        neededForBoot = true;
        options = [ "subvol=@persist" ];
      };
      fileSystems."/.snapshots" = {
        device = "/dev/disk/by-uuid/01609458-0afe-4c33-8b5e-cedaf29e0a8d";
        fsType = "btrfs";
        options = [ "subvol=@snapshots" ];
      };
      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/406B-3311";
        fsType = "vfat";
        options = [
          "fmask=0022"
          "dmask=0022"
        ];
      };

      swapDevices = [ ];
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.enableRedistributableFirmware = true;
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
