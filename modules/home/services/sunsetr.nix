_: {
  flake.modules.sunsetr.home =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        sunsetr
      ];
    };
}
