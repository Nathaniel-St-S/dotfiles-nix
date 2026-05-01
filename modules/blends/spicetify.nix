{ inputs, ... }:
{
  flake.nixosModules.spicetify =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      my.allowedUnfreePackages = [ "spotify" ];

      home-manager.users.${username} =
        { pkgs, ... }:
        {
          home.persistence."/persist".directories = [
            ".config/spotify"
            ".cache/spotify"
          ];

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
    };
}
