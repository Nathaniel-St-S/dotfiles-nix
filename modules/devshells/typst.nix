{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.typst = pkgs.mkShell {
        packages =
          with pkgs;
          [
            typst
            typstyle
            tinymist
          ]
          ++ (with typstPackages; [
            cetz
            cetz-plot
          ]);
        shellHook = ''
          echo " Typst $(typst --version)"
        '';
      };
    };
}
