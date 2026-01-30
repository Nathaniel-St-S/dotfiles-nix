{ inputs, ... }:
{
  flake.modules.nixos.spicetify = {
    my.allowedUnfreePackages = [ "spotify" ];
  };

  flake.modules.homeManager.spicetify =
    { pkgs, ... }:
    {
      programs.spicetify =
        let
          spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
        in
        {
          enable = true;
          enabledExtensions = with spicePkgs.extensions; [
            adblockify
            hidePodcasts
            shuffle
            keyboardShortcut
          ];
          theme = spicePkgs.themes.comfy;
          colorScheme = "Spotify";
        };
    };
}
