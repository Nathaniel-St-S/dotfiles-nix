_: {
  flake.modules.loupe.home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        loupe
      ];

      xdg.mimeApps.defaultApplications = {
        "image/jpeg" = "loupe";
        "image/png" = "loupe";
        "image/gif" = "loupe";
        "image/webp" = "loupe";
        "image/bmp" = "loupe";
      };
    };
}
