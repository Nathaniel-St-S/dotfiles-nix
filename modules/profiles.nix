{ config, ... }:
let
  n = config.flake.nixosModules;
  hm = config.flake.homeManagerModules;
  p = config.flake.profiles;
in
{
  flake.profiles.minimal =
    { ... }:
    {
      imports = with n; [
        audio
        base
        bluetooth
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

  flake.profiles.base =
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

  flake.profiles.laptop =
    { ... }:
    {
      imports = [
        p.base
        n.power
        n.nvim
      ];
    };

  flake.profiles.shell =
    { config, ... }:
    {
      imports = with n; [
        zsh
        nushell
        zoxide
        nh
      ];
      home-manager.users.${config.my.username}.imports = with hm; [
        oh-my-posh
        nix-index
      ];
    };

  flake.profiles.graphical =
    { config, ... }:
    {
      imports =  [
        p.shell
        n.niri
        n.eww
        n.sioyek
        n.zen
        n.spicetify
        n.obsidian
        n.rofi
      ];
      home-manager.users.${config.my.username}.imports = with hm; [
        gtk
        ghostty
        hypridle
        hyprlock
        sunsetr
      ];
    };

  flake.profiles.bin =
    { config, ... }:
    {
      imports = with n; [
        addbooks
        colors
      ];
      home-manager.users.${config.my.username}.imports = with hm; [
        addmovies
        addmusic
        devshell-init
        sysinfo
      ];
    };

  flake.profiles.hmBase =
    { config, ... }:
    {
      home-manager.users.${config.my.username}.imports = with hm; [
        dev
        env
        git
        xdg
      ];
    };
}
