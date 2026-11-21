_: {
  flake.hardware.sinixt =
    {
      config,
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

      boot = {
        kernelModules = [ "kvm-amd" ];
        kernelParams = [ "amdgpu.ppfeaturemask=0xfffd7fff" ];
        extraModulePackages = [ ];
        initrd = {
          kernelModules = [ ];
          availableKernelModules = [
            "nvme"
            "ahci"
            "xhci_pci"
            "usbhid"
            "usb_storage"
            "sd_mod"
          ];
        };
      };

      fileSystems."/data" = {
        device = "/dev/disk/by-uuid/9b794f49-2ee9-4d6b-9176-a13eab0d3f81";
        fsType = "btrfs";
        options = [
          "defaults"
          "nofail"
        ];
      };
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware = {
        amdgpu.opencl.enable = true;
        enableRedistributableFirmware = true;
        cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
      };
    };
}
