_: {
  flake.modules.settings.system = {
    nix = {
      channel.enable = false;
      settings = {
        # omg this and the channel setting above get rid of ~/.nix-profile and ~/.nix-defexpr
        # the two most annoying files ever
        use-xdg-base-directories = true;
        auto-optimise-store = true;
        max-jobs = "auto";
        cores = 0;
        substituters = [
          "https://cache.nixos.org"
          "https://nix-community.cachix.org"
        ];
        extra-substituters = [
          "https://afnix-hydra.s3-bulk-web.afnix.fr/"
          "https://noctalia.cachix.org"
          "https://attic.xuyh0120.win/lantian"
        ];
        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];
        extra-trusted-public-keys = [
          "afnix:oqt801y+IwJ09XRtNDQYCKb7zuCw9DQXQk8fDWPkwxM="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          "lantian:EeAUQ+W+6r7EtwnmYjeVwx5kOGEBpjlBfPlzGlTNvHc="
        ];
        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };
    };

    documentation = {
      enable = false;
      man.enable = false;
      info.enable = false;
      doc.enable = false;
      nixos.enable = false;
    };
  };
}
