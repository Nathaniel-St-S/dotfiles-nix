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
          extraHardware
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
          n.printing
        ];
      };

    laptop =
      { ... }:
      {
        imports = [
          p.base
          n.power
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
          # tmux
        ];
      };

    graphical =
      { config, ... }:
      {
        imports = [
          p.shell
          n.niri
          n.eww
          # n.obsidian
          # n.spicetify
        ];
        home-manager.users.${config.my.username}.imports = with hm; [
          gtk
          kitty
          hypridle
          hyprlock
          sunsetr
          # sioyek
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
          # addmusic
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

    home-server =
      { config, ... }:
      {
        imports = with n; [
          base
          boot
          extraHardware
          locale
          nh
          packages
          settings
          ssh
          user
          # vpn
          server-notifications
        ];
        home-manager.users.${config.my.username}.imports = with hm; [
          dev
          devshell-init
          env
          git
          nix-index
          oh-my-posh
          sysinfo
          zoxide
          zsh
        ];
      };
  };
}
