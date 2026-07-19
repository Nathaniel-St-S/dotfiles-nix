{ inputs, lib, ... }: {
  options.flake = inputs.flake-parts.lib.mkSubmoduleOptions {

    modules = lib.mkOption {
      default = { };
      type = lib.types.attrsOf (
        lib.types.submodule (
          { ... }: {
            options = {
              system = lib.mkOption {
                type = lib.types.deferredModule;
                default = { };
              };
              home = lib.mkOption {
                type = lib.types.deferredModule;
                default = { };
              };
            };
          }
        )
      );

      apply = lib.mapAttrs (
        _name: value: { ... }: {
          imports = [ value.system ];
          home-manager.sharedModules = [ value.home ];
        }
      );
    };

    profiles = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
    };

    hardware = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
    };
  };
}
