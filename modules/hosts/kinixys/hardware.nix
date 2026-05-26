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

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/f8fc5ea4-f5ca-45f5-a234-2d65ccf3deef";
        fsType = "btrfs";
        options = [ "subvol=@" ];
      };
      fileSystems."/nix" = {
        device = "/dev/disk/by-uuid/f8fc5ea4-f5ca-45f5-a234-2d65ccf3deef";
        fsType = "btrfs";
        options = [ "subvol=@nix" ];
      };
      fileSystems."/persist" = {
        device = "/dev/disk/by-uuid/f8fc5ea4-f5ca-45f5-a234-2d65ccf3deef";
        fsType = "btrfs";
        neededForBoot = true;
        options = [ "subvol=@persist" ];
      };
      fileSystems."/.snapshots" = {
        device = "/dev/disk/by-uuid/f8fc5ea4-f5ca-45f5-a234-2d65ccf3deef";
        fsType = "btrfs";
        options = [ "subvol=@snapshots" ];
      };
      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/99CD-594C";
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
