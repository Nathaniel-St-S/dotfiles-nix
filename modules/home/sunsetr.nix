{ ... }:
{
  flake.homeManagerModules.sunsetr =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        sunsetr
      ];
    };
}
