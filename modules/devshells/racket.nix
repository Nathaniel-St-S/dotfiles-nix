{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.racket = pkgs.mkShell {
        packages = with pkgs; [
          racket
          graphviz
          (pkgs.writeShellScriptBin "racket-setup" ''
            echo "Installing racket-langserver..."
            raco pkg install --auto --batch --skip-installed racket-langserver

            echo "Installing fsm..."
            raco pkg install --auto --batch --skip-installed https://github.com/morazanm/fsm.git

            echo " Done!"
          '')
        ];
        shellHook = ''
          echo "󰘧 $(racket --version)"

          if ! raco pkg show racket-langserver &>/dev/null || ! raco pkg show fsm &>/dev/null; then
            echo "  First time setup — run: racket-setup"
          fi
        '';
      };
    };
}
