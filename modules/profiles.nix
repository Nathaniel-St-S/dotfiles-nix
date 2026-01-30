{ config, ... }:
let
  n = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
  np = config.flake.profiles.nixos;
  hp = config.flake.profiles.homeManager;
in
{
  flake.profiles.nixos.minimal = {
    imports = with n; [
      audio
      bluetooth
      boot
      extra-hardware
      locale
      networking
      packages
      security
      ssh
      user
    ];
  };

  flake.profiles.nixos.base = {
    imports = [
      np.minimal
      n.display
      n.fonts
      n.nh
      n.nix-settings
      n.portal
      n.printing
      n.zsh
    ];
  };

  flake.profiles.nixos.laptop = {
    imports = [
      np.base
      n.laptop
    ];
  };

  flake.profiles.nixos.desktop = {
    imports = [
      np.base
    ];
  };

  flake.profiles.homeManager.minimal = {
    imports = with hm; [
      base
      dev
      env
      git
      xdg
    ];
  };

  flake.profiles.homeManager.zsh = {
    imports = with hm; [
      zsh
      zoxide
      oh-my-posh
    ];
  };

  flake.profiles.homeManager.nushell = {
    imports = with hm; [
      nushell
      zoxide
      oh-my-posh
    ];
  };

  flake.profiles.homeManager.shell = {
    imports = with hm; [
      zsh
      nushell
      oh-my-posh
      zoxide
      nix-index
    ];
  };

  flake.profiles.homeManager.base = {
    imports = [
      hp.minimal
      hp.shell
      hm.nvim
      hm.ghostty
    ];
  };

  flake.profiles.homeManager.graphical = {
    imports = [
      hp.base
      hm.gtk
      hm.hypridle
      hm.hyprlock
      hm.sioyek
      hm.zen
    ];
  };

  flake.profiles.homeManager.bin = {
    imports = with hm; [
      addbooks
      addmovies
      addmusic
      devshell-init
      theme-scripts
      sysinfo
      ts-ssh
    ];
  };
}
