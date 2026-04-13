{ inputs, ... }:
{
  flake.nixosModules.spicetify =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      my.allowedUnfreePackages = [ "spotify" ];

      persist.home.directories = [
        ".config/spotify"
        ".cache/spotify"
      ];

      home-manager.users.${username} =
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
              colorScheme = "Everforest";
            };
        };
    };
}
