_: {
  perSystem =
    { pkgs, ... }:
    {
      devShells.python = pkgs.mkShell {
        packages = with pkgs; [
          python3
          basedpyright
          ruff
          black
        ];
        shellHook = ''
          echo " $(python3 --version)"
        '';
      };
    };
}
