_: {
  local.modules.user.system =
    {
      inputs,
      dlib,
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
        users = {
          root.hashedPassword = "!";
          ${username} = {
            isNormalUser = true;
            uid = 1000;
            hashedPasswordFile = config.age.secrets."${username}-password".path;
            shell = pkgs.zsh;
            openssh.authorizedKeys.keys = dlib.ssh.allKeys;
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
