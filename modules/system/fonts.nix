{ ... }:
{
  flake.modules.nixos.fonts =
    { pkgs, ... }:
    {
      fonts = {
        enableDefaultPackages = true;
        packages =
          with pkgs;
          let
            feather-font = pkgs.stdenv.mkDerivation {
              pname = "feather-font";
              version = "1.0.0";
              src = pkgs.fetchFromGitHub {
                owner = "AT-UI";
                repo = "feather-font";
                rev = "master";
                hash = "sha256-W4CHvOEOYkhBtwfphuDIosQSOgEKcs+It9WPb2Au0jo";
              };
              dontUnpack = false;
              installPhase = ''
                mkdir -p $out/share/fonts/truetype
                cp src/fonts/feather.ttf $out/share/fonts/truetype/feather.ttf
              '';
            };
          in
          [
            maple-mono.NF-CN-unhinted
            noto-fonts
            noto-fonts-cjk-sans
            noto-fonts-cjk-serif
            noto-fonts-color-emoji
            font-awesome
            rubik
            roboto
            (google-fonts.override { fonts = [ "Pacifico" ]; })
            comic-mono
            dejavu_fonts
            liberation_ttf
            material-symbols
            feather-font
          ];
        fontconfig.defaultFonts = {
          monospace = [ "Maple Mono NF CN" ];
          sansSerif = [ "Rubik" ];
        };
      };
    };
}
