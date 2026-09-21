_: {
  flake.modules.davinciResolve.system =
    { pkgs, ... }:
    {
      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };

      my.allowedUnfreePackages = [
        "davinci-resolve"
        "davinci-resolve-studio"
      ];

      environment.systemPackages = [
        pkgs.davinci-resolve
      ];
    };
}
