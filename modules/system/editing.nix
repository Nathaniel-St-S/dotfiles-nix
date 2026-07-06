_: {
  flake.nixosModules.editing =
    {
      pkgs,
      config,
      ...
    }:
    {
      boot = {
        extraModulePackages = with config.boot.kernelPackages; [
          v4l2loopback
        ];
        kernelModules = [ "v4l2loopback" ];
        extraModprobeConfig = ''
          options v4l2loopback exclusive_caps=1 card_label="OBS Virtual Camera"
        '';
      };

      hardware = {
        graphics = {
          enable = true;
          enable32Bit = true;
        };
        opentabletdriver.enable = true;
      };

      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
        jack.enable = true;
      };

      my.allowedUnfreePackages = [
        "davinci-resolve"
        "davinci-resolve-studio"
      ];

      environment.systemPackages = with pkgs; [
        obs-studio
        qpwgraph
        easyeffects
        davinci-resolve
        audacity
        gimp
        blender
        pkgsRocm.blender
        krita
      ];
    };
}
