{ self, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      hosts =
        self.nixosConfigurations |> lib.filterAttrs (_: c: c.config.nixpkgs.hostPlatform.system == system);

      noctaliaHosts =
        hosts
        |> lib.filterAttrs (
          _: c:
          let
            hm = c.config.home-manager.users.${c.config.my.username};
          in
          hm.programs.noctalia.enable or false
        );

      noctaliaValidate =
        name: c:
        let
          hm = c.config.home-manager.users.${c.config.my.username};
          noctaliaFiles =
            hm.xdg.configFile
            |> lib.filterAttrs (
              path: _:
              lib.hasPrefix "noctalia/" path && (lib.hasSuffix ".toml" path || lib.hasSuffix ".json" path)
            );
          checkCmds =
            noctaliaFiles
            |> lib.mapAttrsToList (
              path: f:
              if lib.hasSuffix ".json" path then
                "jq empty ${f.source}"
              else
                ''python3 -c 'import sys, tomllib; tomllib.load(open(sys.argv[1], "rb"))' ${f.source}''
            )
            |> lib.concatStringsSep "\n";
        in
        pkgs.runCommand "noctalia-validate-${name}"
          {
            nativeBuildInputs = [
              pkgs.jq
              pkgs.python3
            ];
          }
          ''
            ${
              if checkCmds == "" then
                "echo 'No noctalia TOML/JSON files found in xdg.configFile' >&2; exit 1"
              else
                checkCmds
            }
            touch $out
          '';

      niriHosts = hosts |> lib.filterAttrs (_: c: c.config.programs.niri.enable or false);

      niriValidate =
        name: c:
        let
          hm = c.config.home-manager.users.${c.config.my.username};
          files = hm.xdg.configFile |> lib.filterAttrs (path: _: lib.hasPrefix "niri/" path);
          copyCmds =
            files
            |> lib.mapAttrsToList (path: f: "cp ${f.source} cfg/${baseNameOf path}")
            |> lib.concatStringsSep "\n";
        in
        pkgs.runCommand "niri-validate-${name}" { nativeBuildInputs = [ pkgs.niri ]; } ''
          mkdir cfg
          ${copyCmds}
          touch cfg/noctalia.kdl
          niri validate -c cfg/config.kdl
          touch $out
        '';

      umbrielHosts = hosts |> lib.filterAttrs (_: c: c.config.programs.umbriel.enable or false);

      umbrielValidate =
        name: c:
        let
          hm = c.config.home-manager.users.${c.config.my.username};
          umbrielPkg = c.config.programs.umbriel.package;
          files = hm.xdg.configFile |> lib.filterAttrs (path: _: lib.hasPrefix "umbriel/" path);
          copyCmds =
            files
            |> lib.mapAttrsToList (path: f: "cp ${f.source} cfg/umbriel/${baseNameOf path}")
            |> lib.concatStringsSep "\n";
        in
        pkgs.runCommand "umbriel-validate-${name}" { nativeBuildInputs = [ umbrielPkg ]; } ''
          mkdir -p cfg/umbriel
          ${copyCmds}
          XDG_CONFIG_HOME="$PWD/cfg" umbriel config validate
          touch $out
        '';

      mangoHosts = hosts |> lib.filterAttrs (_: c: c.config.programs.mango.enable or false);

      mangoValidate =
        name: c:
        let
          hm = c.config.home-manager.users.${c.config.my.username};
          mangoPkg = c.config.programs.mango.package;
          files = hm.xdg.configFile |> lib.filterAttrs (path: _: lib.hasPrefix "mango/" path);
          copyCmds =
            files
            |> lib.mapAttrsToList (path: f: "cp ${f.source} cfg/.config/mango/${baseNameOf path}")
            |> lib.concatStringsSep "\n";
        in
        pkgs.runCommand "mango-validate-${name}" { nativeBuildInputs = [ mangoPkg ]; } ''
          mkdir -p cfg/.config/mango
          ${copyCmds}
          HOME="$PWD/cfg" mango -c "$PWD/cfg/.config/mango/config.conf" -p
          touch $out
        '';
    in
    {
      checks =
        (hosts |> lib.mapAttrs' (name: c: lib.nameValuePair "host-${name}" c.config.system.build.toplevel))
        // (niriHosts |> lib.mapAttrs' (name: c: lib.nameValuePair "niri-${name}" (niriValidate name c)))
        // (
          noctaliaHosts
          |> lib.mapAttrs' (name: c: lib.nameValuePair "noctalia-${name}" (noctaliaValidate name c))
        )
        // (
          umbrielHosts
          |> lib.mapAttrs' (name: c: lib.nameValuePair "umbriel-${name}" (umbrielValidate name c))
        )
        // (
          mangoHosts |> lib.mapAttrs' (name: c: lib.nameValuePair "mango-${name}" (mangoValidate name c))
        );

      packages =
        hosts |> lib.mapAttrs' (name: c: lib.nameValuePair "vm-${name}" c.config.system.build.vm);

      apps =
        hosts
        |> lib.mapAttrs' (
          name: c:
          lib.nameValuePair "vm-${name}" {
            type = "app";
            program = "${c.config.system.build.vm}/bin/run-${name}-vm";
          }
        );
    };
}
