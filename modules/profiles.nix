{ config, ... }:
let
  m = config.flake.modules;
  p = config.flake.profiles;
  h = config.flake.hardware;
in
{
  flake.profiles = {
    minimal = {
      imports = with m; [
        audio
        globals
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

    nixosCore = {
      imports = [
        p.minimal
      ]
      ++ (with m; [
        fonts
        nh
        portal
      ]);
    };

    shell = {
      imports = with m; [
        nh
        zsh
        oh-my-posh
        carapace
        nix-index
        nix-compat
        zoxide
        nushell
        nvim
        tmux
      ];
    };

    graphical = {
      imports = with m; [
        # eww
        # mpv
        niri
        files
        printing
        spotify
        gtk
        zen
        noctalia
        # rofi
        # kitty
        ghostty
        # clipse
        loupe
        # swaync
        # sunsetr
        # hypridle
        # hyprlock
        # batsignal
        libreoffice
        nextcloud
        # vscode # [TODO]: Remove after marco's AI class.
      ];
    };

    editing = {
      imports = with m; [
        art
        blender
        davinciResolve
        obs
      ];
    };

    bin = {
      imports = with m; [
        addbooks
        addmovies
        addmusic
        devshell-init
        sysinfo
        colors
      ];
    };

    homeManagerCore = {
      imports = with m; [
        dev
        sessionVars
        git
        xdg
      ];
    };

    kinixys = {
      imports = [
        h.kinixys
      ]
      ++ (with p; [
        nixosCore
        homeManagerCore
        # bin
        shell
        graphical
      ])
      ++ (with m; [
        noctalia-greeter
        mullvad
        keyd
        preservation
        zram
        power
        bluetooth
        fingerprint
        # battery-protection
        # art
        obs
        # virtualisation
      ]);
    };

    sinixt = {
      imports = [
        h.sinixt
      ]
      ++ (with p; [
        nixosCore
        homeManagerCore
        # bin
        shell
        graphical
      ])
      ++ (with m; [
        noctalia-greeter
        mullvad
        keyd
        preservation
        zram
        obs
        steam
        power
        vesktop
        # virtualisation
        # virtualMachines
      ]);
    };

  };
}
