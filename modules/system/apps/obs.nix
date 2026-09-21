_: {
  flake.modules.obs.system =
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

      programs.obs-studio = {
        enable = true;
        plugins = with pkgs.obs-studio-plugins; [
          wlrobs
          obs-pipewire-audio-capture
          obs-vaapi
        ];
      };
    };
}
