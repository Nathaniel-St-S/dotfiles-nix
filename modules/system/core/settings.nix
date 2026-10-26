_: {
  flake.modules.settings.system = { self, ... }: {
    system.configurationRevision = self.rev or self.dirtyRev or null;
    nix = {
      optimise.automatic = true; # replaces auto-optimise-store
      channel.enable = false;
      settings = {
        # omg this and the channel setting above get rid of ~/.nix-profile and ~/.nix-defexpr
        # the two most annoying files ever
        use-xdg-base-directories = true;
        warn-dirty = false;
        flake-registry = "";
        min-free = 5 * 1024 * 1024 * 1024; # 5G
        max-free = 20 * 1024 * 1024 * 1024; # 20G
        log-lines = 50;
        connect-timeout = 5;
        extra-substituters = [
          "https://afnix-hydra.s3-bulk-web.afnix.fr/" # lix cache
          "https://noctalia.cachix.org" # noctalia bindings for nixos
          "https://nix-community.cachix.org" # extra nix community cache
        ];
        extra-trusted-public-keys = [
          "afnix:oqt801y+IwJ09XRtNDQYCKb7zuCw9DQXQk8fDWPkwxM=" # lix pkgs key
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" # noctalia key
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" # community cache key
        ];
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        fallback = true; # build from source if a cache is down. *cough* *cough* xdd
      };
    };
    documentation.enable = false;
  };
}
