{ lib, config, ... }:
{
  options.my = {
    username = lib.mkOption {
      type = lib.types.str;
      default = "nathaniels";
    };
    homeDirectory = lib.mkOption {
      type = lib.types.str;
      default = "/home/${config.my.username}";
    };
    stateVersion = lib.mkOption {
      type = lib.types.str;
      default = "25.11";
    };
  };

  options.flake.hardware = lib.mkOption {
    type = lib.types.attrsOf lib.types.deferredModule;
    default = { };
    description = "Hardware modules";
  };

  options.flake.profiles = {
    nixos = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
      description = "NixOS profiles";
    };
    homeManager = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
      description = "Home Manager profiles";
    };
  };
}
