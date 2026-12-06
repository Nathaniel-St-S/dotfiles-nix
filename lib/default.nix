{ inputs, lib }:
lib.fix (dlib: {
  apps = import ./apps.nix { inherit lib; };
  kdl = import ./kdl.nix { inherit lib; };
  keys = import ./keys.nix {
    inherit lib;
    inherit (dlib) kdl;
  };
  ssh = import ./ssh.nix { inherit inputs lib; };
  mkHost = import ./mkHost.nix { inherit inputs lib dlib; };
})
