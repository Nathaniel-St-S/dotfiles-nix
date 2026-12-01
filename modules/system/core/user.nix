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
            openssh.authorizedKeys.keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINiXoh2BrTzjZZLCbyCMEOC0qBLs54hd6y4v4lIxfolU savoury.nathaniel@gmail.com"
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP8Jt519Su1Eu/JNwrdt2rFz/eyQpwNAdhvMJW8V6V2l savoury.nathaniel@gmail.com"
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM4FXi8IYuotnKauMXDv5sMKmLa6eiBF/XCjKzadZIPy savoury.nathaniel@gmail.com"
            ];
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
