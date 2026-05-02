{ ... }:
{
  flake.nixosModules.packages =
    {
      lib,
      inputs,
      pkgs,
      config,
      ...
    }:
    let
      cfg = config.my;
    in
    {
      options.my = {
        allowUnfree = lib.mkEnableOption "globally allow all unfree packages";
        allowedUnfreePackages = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
        };
        packageSet = lib.mkOption {
          type = lib.types.enum [
            "desktop"
            "server"
          ];
          default = "desktop";
        };
      };

      config = {
        # NUR and Lix
        nixpkgs.overlays = lib.mkMerge [
          [
            (final: prev: {
              inherit (prev.lixPackageSets.latest)
                nixpkgs-review
                nix-eval-jobs
                nix-fast-build
                colmena
                ;
            })
          ]
          (lib.mkIf (cfg.packageSet == "desktop") [
            inputs.nix-cachyos-kernel.overlays.pinned
          ])
        ];

        nix.package = pkgs.lixPackageSets.latest.lix;

        # Packages
        nixpkgs.config.allowUnfreePredicate =
          pkg: config.my.allowUnfree || builtins.elem (lib.getName pkg) config.my.allowedUnfreePackages;
        environment.systemPackages =
          with pkgs;
          if cfg.packageSet == "desktop" then
            [
              #Core Utils
              pciutils
              inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default

              # Nice to haves
              sioyek
              loupe

              # Compression tools
              zip
              unzip

              # Programming languages
              zig
              typst
              racket
              python315

              # Formatters
              nixfmt
              nixfmt-tree

            ]
          else
            [
              # System essentials
              psmisc
              file
              gnumake
              htop
              lshw
              pciutils
              tmux

              # Boot & hardware
              efibootmgr
              kitty.terminfo
              ghostty.terminfo

              # Storage management
              parted
              gptfdisk
              dosfstools
              smartmontools
              testdisk
              ddrescue
              mbuffer
              zfs-prune-snapshots

              # System-level compression
              zip
              unzip
              p7zip
              xz
              pigz
              zstd
              lz4

              # Network infrastructure & diagnostics
              wget
              curl
              httpie
              rsync
              jq
              jless
              ethtool
              bridge-utils
              conntrack-tools
              dnsutils
              traceroute
              mtr
              tcpdump
              nmap
              iperf3
              lsof
              speedtest-cli
              iftop
              nethogs
              samba
              nftables
              nftrace
              ncdu
              strace
              ltrace

              # System monitoring & performance
              sysstat
              iotop
              lnav

              # Containers
              podman-compose
              podman-tui
              dive
              skopeo
              buildah
              crane
              ctop

              # Media
              ffmpeg-full
              flac
              sox
              imagemagick
              mkvtoolnix
              mediainfo
              exiftool
              eyed3

              # Backups
              rclone
              age
              inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
              pv

              # Mail service
              msmtp
              mailutils

            ];
      };
    };
}
