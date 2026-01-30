{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.web = pkgs.mkShell {
        packages = with pkgs; [
          nodejs
          typescript
          tombi
          yaml-language-server
          emmet-language-server
          nodePackages.typescript-language-server
          nodePackages.vscode-langservers-extracted
          nodePackages.prettier
          nodePackages.eslint
          elmPackages.elm
          elmPackages.elm-language-server
          elmPackages.elm-format
        ];
        shellHook = ''
          echo " Node $(node --version) | TypeScript $(tsc --version)"
        '';
      };
    };
}
