{ lib }:
dir:
let
  walk =
    path:
    builtins.readDir path
    |> lib.mapAttrsToList (
      name: type:
      let
        p = path + "/${name}";
      in
      if lib.hasPrefix "_" name then
        [ ]
      else if type == "directory" then
        walk p
      else if type == "regular" && lib.hasSuffix ".nix" name then
        [ p ]
      else
        [ ]
    )
    |> lib.flatten;
in
walk dir
