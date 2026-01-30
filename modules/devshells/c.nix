{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.c = pkgs.mkShell {
        packages = with pkgs; [
          gcc
          clang
          clang-tools
          cmake
          gnumake
          ninja
          pkg-config
          gdb
          valgrind
        ];
        shellHook = ''
          echo "  C/C++ — $(gcc --version | head -1)"
        '';
      };
    };
}
