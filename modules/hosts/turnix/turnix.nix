_: {
  local.hosts.turnix = {
    stateVersion = "26.05";
    disk = "/dev/disk/by-id/nvme-Micron_3400_MTFDKBA512TFH_222839882938";
    kernel = "latest";
    facterReport = ./facter.json;

    profiles = [
      "shell"
      "graphical"
      "workstation"
      "laptop"
    ];
    # fingerprint: [TODO] add this back when the module is merged.
    modules = [
      "art"
      "niri"
    ];

    homeModules = [
      {
        my.niri.outputs."eDP-1" = {
          scale = 1.333;
          vrr = true;
        };
      }

      {
        my.umbriel.outputs."eDP-1" = {
          scale = 1.333;
          vrr = "always";
        };
      }

      # {
      #   my.mango.outputs."eDP-1" = {
      #     scale = 1.333;
      #     vrr = true;
      #   };
      # }

      { my.defaults.fileManager = "luciole"; }

    ];
  };
}
