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

      programs.zsh = {
        enable = true;
        shellInit = ''
          export ZDOTDIR="$HOME/.config/zsh"
        '';
      };

      age.secrets."${username}-password".file = "${inputs.secrets}/users/${username}/password.age";

      users.users.root.hashedPassword = "!";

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
