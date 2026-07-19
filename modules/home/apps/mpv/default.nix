_: {
  flake.modules.mpv.home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        mpv
        ffmpeg
        wl-clipboard
        curl
      ];
      fonts.fontconfig.enable = true;

      home.file = {
        "Pictures/mpv-screenshots/.keep".text = "";
        "Videos/mpv-gifs/.keep".text = "";
      };
    };
}
