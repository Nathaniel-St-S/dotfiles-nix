{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.python = pkgs.mkShell {
        packages = with pkgs; [
          python3
          pyright
          ruff
          black
          python3Packages.debugpy
          python3Packages.pip
        ];
        shellHook = ''
          echo " $(python3 --version)"
        '';
      };
    };
}
