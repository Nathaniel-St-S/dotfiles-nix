_: {
  flake.modules.nix-compat.system = { pkgs, ... }: {
    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
    ];
    services.envfs.enable = true;
  };
}
