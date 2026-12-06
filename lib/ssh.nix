{ inputs, lib }:
let
  hostsDir = "${inputs.secrets}/hosts";

  hostKeys =
    builtins.readDir hostsDir
    |> lib.filterAttrs (
      name: type: type == "directory" && builtins.pathExists "${hostsDir}/${name}/ssh-key.pub"
    )
    |> lib.mapAttrs (name: _: lib.trim (builtins.readFile "${hostsDir}/${name}/ssh-key.pub"));

  allKeys = lib.attrValues hostKeys;

  allowedSigners =
    email:
    allKeys
    |> map (key: "${email} ${key}")
    |> lib.concatStringsSep "\n"
    |> (s: "${s}\n");
in
{
  inherit hostKeys allKeys allowedSigners;
}
