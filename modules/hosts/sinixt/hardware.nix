{ ... }:
{
  flake.hardware.sinixt =
    {
      config,
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "ahci"
        "xhci_pci"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.kernelParams = [ "amdgpu.ppfeaturemask=0xfffd7fff" ];
      boot.extraModulePackages = [ ];

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/1988a842-3cfa-429c-a912-27b4a246d3fb";
        fsType = "btrfs";
        options = [ "subvol=@" ];
      };
      fileSystems."/nix" = {
        device = "/dev/disk/by-uuid/1988a842-3cfa-429c-a912-27b4a246d3fb";
        fsType = "btrfs";
        options = [ "subvol=@nix" ];
      };
      fileSystems."/persist" = {
        device = "/dev/disk/by-uuid/1988a842-3cfa-429c-a912-27b4a246d3fb";
        fsType = "btrfs";
        neededForBoot = true;
        options = [ "subvol=@persist" ];
      };
      fileSystems."/.snapshots" = {
        device = "/dev/disk/by-uuid/1988a842-3cfa-429c-a912-27b4a246d3fb";
        fsType = "btrfs";
        options = [ "subvol=@snapshots" ];
      };
      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/E851-7EA7";
        fsType = "vfat";
        options = [
          "fmask=0022"
          "dmask=0022"
        ];
      };
      fileSystems."/data" = {
        device = "/dev/disk/by-uuid/9b794f49-2ee9-4d6b-9176-a13eab0d3f81";
        fsType = "btrfs";
        options = [
          "defaults"
          "nofail"
        ];
      };
      swapDevices = [
        {
          device = "/persist/swapfile";
          size = 8192;
          options = [ "pri=10" ];
        }
      ];
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.amdgpu.opencl.enable = true;
      hardware.enableRedistributableFirmware = true;
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
