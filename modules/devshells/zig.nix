{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      devShells.zig = pkgs.mkShell {
        packages = with pkgs; [
          zig
          zls
        ];
        shellHook = ''
          echo " Zig $(zig version)"
        '';
      };
    };
}
