_: {
  local.modules.fonts.system =
    { config, pkgs, ... }:
    let
      inherit (config.my.theme) fonts;
    in
    {
      fonts = {
        enableDefaultPackages = true;
        packages = [
          fonts.mono.package
          fonts.sans.package
        ]
        ++ (with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
          noto-fonts-color-emoji
          roboto
          dejavu_fonts
          liberation_ttf
        ]);
        fontconfig.defaultFonts = {
          monospace = [ fonts.mono.fontconfig ];
          sansSerif = [ fonts.sans.name ];
        };
      };
    };
}
