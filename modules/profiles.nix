{ config, ... }:
let
  n = config.flake.nixosModules;
  hm = config.flake.homeManagerModules;
  p = config.flake.profiles;
in
{
  flake.profiles = {
    minimal =
      { ... }:
      {
        imports = with n; [
          audio
          base
          boot
          locale
          networking
          packages
          security
          settings
          ssh
          user
        ];
      };

    base =
      { ... }:
      {
        imports = [
          p.minimal
          n.display
          n.fonts
          n.nh
          n.portal
        ];
      };

    laptop =
      { ... }:
      {
        imports = [
          p.base
          n.laptop
          n.bluetooth
        ];
      };

    shell =
      { config, ... }:
      {
        imports = with n; [
          nh
        ];
        home-manager.users.${config.my.username}.imports = with hm; [
          zsh
          oh-my-posh
          # nix-index
          zoxide
          nushell
          nvim
          tmux
        ];
      };

    graphical =
      { config, ... }:
      {
        imports = [
          p.shell
          n.niri
          n.eww
          n.files
          n.printing
          # n.obsidian
          # n.spicetify
          n.discord
        ];
        home-manager.users.${config.my.username}.imports = with hm; [
          gtk
          kitty
          hypridle
          hyprlock
          sunsetr
          sioyek
          clipse
          rofi
          zen
        ];
      };

    bin =
      { config, ... }:
      {
        imports = with n; [
          addbooks
        ];
        home-manager.users.${config.my.username}.imports = with hm; [
          addmovies
          addmusic
          devshell-init
          sysinfo
          colors
        ];
      };

    hmBase =
      { config, ... }:
      {
        home-manager.users.${config.my.username}.imports = with hm; [
          dev
          env
          git
          xdg
        ];
      };
  };
}
