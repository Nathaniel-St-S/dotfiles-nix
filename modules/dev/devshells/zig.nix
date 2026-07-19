_: {
  perSystem =
    { pkgs, ... }:
    {
      devShells.zig = pkgs.mkShell {
        packages = with pkgs; [
          zig
          zls
          lldb
        ];

        shellHook = ''
          echo " Zig $(zig version)"
        '';
      };
    };
}
