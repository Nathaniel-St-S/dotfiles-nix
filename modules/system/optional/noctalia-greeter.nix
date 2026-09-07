{ inputs, ... }: {
  flake.modules.noctalia-greeter.system =
    { pkgs, ... }:
    {
      imports = [ inputs.noctalia-greeter.nixosModules.default ];
      services.seatd.enable = true;
      programs.noctalia-greeter = {
        enable = true;
        settings = {
          cursor = {
            theme = "Bibata-Modern-Ice";
            size = 24;
            path = "${pkgs.bibata-cursors}/share/icons";
          };
          keyboard.layout = "us";
        };
        passwordless-sync-users = [ "nathaniels" ];
      };
    };
}
