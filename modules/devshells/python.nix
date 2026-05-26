_: {
  perSystem =
    { pkgs, ... }:
    let
      python =
        (pkgs.python313.override {
          packageOverrides = self: super: {
            imbalanced-learn = super.imbalanced-learn.overrideAttrs (old: {
              propagatedBuildInputs = (old.propagatedBuildInputs or [ ]) ++ [ self.sklearn-compat ];
            });
          };
        }).withPackages
          (
            ps: with ps; [
              debugpy
              pip
              pandas
              numpy
              matplotlib
              sklearn-compat
              imbalanced-learn
              kaggle
              kagglehub
            ]
          );
    in
    {
      devShells.python = pkgs.mkShell {
        packages = with pkgs; [
          python
          pyright
          ruff
          black
        ];
        shellHook = ''
          echo " $(python3 --version)"
        '';
      };
    };
}
