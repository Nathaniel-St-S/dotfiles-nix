{ ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      raylibDeps = with pkgs; [
        libGL
        libX11
        libXcursor
        libXi
        libXinerama
        libXrandr
        wayland
        libxkbcommon
      ];
    in
    {
      devShells.zig = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          zig
          zls
          lldb
          pkg-config
          wayland-scanner
        ];

        buildInputs = raylibDeps;

        shellHook = ''
          export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath raylibDeps}:$LD_LIBRARY_PATH"
          echo " Zig $(zig version)"
        '';
      };
    };
}
