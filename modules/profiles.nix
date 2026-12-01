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
        btrfs-backups
        disko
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
        niri
        gnome-desktop
        kde-connect
        files
        printing
        spotify
        gtk
        zen
        noctalia
        ghostty
        loupe
        libreoffice
        nextcloud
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
        shell
        graphical
      ])
      ++ (with m; [
        noctalia-greeter
        mullvad
        steam
        keyd
        preservation
        zram
        power
        bluetooth
        fingerprint
        obs
      ]);
    };

    turnix = {
      imports = [
        h.turnix
      ]
      ++ (with p; [
        nixosCore
        homeManagerCore
        shell
        graphical
        editing
      ])
      ++ (with m; [
        noctalia-greeter
        mullvad
        steam
        keyd
        preservation
        zram
        power
        bluetooth
        # fingerprint # [TODO] : Add this back when the module is merged.
        vesktop
      ]);
    };

    sinixt = {
      imports = [
        h.sinixt
      ]
      ++ (with p; [
        nixosCore
        homeManagerCore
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
      ]);
    };

  };
}
