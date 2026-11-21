_: {
  flake.hardware.kinixys =
    {
      config,
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot = {
        kernelParams = [
          "i915.force_probe=!a7a1"
          "xe.force_probe=a7a1"
        ];
        extraModulePackages = [ ];
        kernelModules = [ "kvm-intel" ];
        initrd = {
          kernelModules = [ ];
          availableKernelModules = [
            "xhci_pci"
            "thunderbolt"
            "nvme"
            "usb_storage"
            "sd_mod"
            "btrfs"
          ];
        };
      };

      swapDevices = [ ];
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.enableRedistributableFirmware = true;
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
