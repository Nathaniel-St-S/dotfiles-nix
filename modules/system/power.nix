{ inputs, ... }: {
  flake.nixosModules.power = {
    imports = [ inputs.auto-cpufreq.nixosModules.default ];
    powerManagement.enable = false;
    services = {
      thermald.enable = false;
      tlp.enable = false;
    };
    programs.auto-cpufreq = {
      enable = true;
    };
  };
}
