{ ... }:
{
  flake.nixosModules.user =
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

      age.secrets."${username}-password".file = "${inputs.secrets}/age/${username}.age";

      users.users.${username} = {
        isNormalUser = true;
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
}
