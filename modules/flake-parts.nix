{ inputs, lib, ... }:
{
  options.flake = inputs.flake-parts.lib.mkSubmoduleOptions {
    homeManagerModules = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
    };
    hardware = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
    };
    profiles = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
    };
  };

  config = {
    systems = [ "x86_64-linux" ];
  };
}
