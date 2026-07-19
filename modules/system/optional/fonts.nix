_: {
  flake.modules.fonts.system =
    { pkgs, ... }:
    {
      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          maple-mono.NF-CN-unhinted
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
          noto-fonts-color-emoji
          rubik
          roboto
          dejavu_fonts
          liberation_ttf
        ];
        fontconfig.defaultFonts = {
          monospace = [ "Maple Mono NF CN" ];
          sansSerif = [ "Rubik" ];
        };
      };
    };
}
