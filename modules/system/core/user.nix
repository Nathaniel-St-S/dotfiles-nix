_: {
  flake.modules.user.system =
    {
      inputs,
      pkgs,
      config,
      ...
    }:
    let
      username = config.my.username;
    in
    {

      systemd.sysusers.enable = false;
      services.userborn.enable = true;

      age.secrets."${username}-password".file = "${inputs.secrets}/users/${username}/password.age";

      users = {
        mutableUsers = false;
        groups.greeter.gid = 985;
        users = {
          root.hashedPassword = "!";
          greeter.uid = 992;
          ${username} = {
            isNormalUser = true;
            uid = 1000;
            hashedPasswordFile = config.age.secrets."${username}-password".path;
            shell = pkgs.zsh;
            extraGroups = [
              "wheel"
              "networkmanager"
              "audio"
              "video"
              "input"
              "keyd"
            ];
          };
        };
      };
    };
}
