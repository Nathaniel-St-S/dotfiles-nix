{ lib }:
let
  inherit (lib)
    boolToString
    concatMapStringsSep
    concatStringsSep
    isBool
    isString
    mapAttrsToList
    optionalString
    ;

  quote = builtins.toJSON;

  propValue =
    v:
    if isBool v then
      boolToString v
    else if isString v then
      quote v
    else
      toString v;

  props = attrs: attrs |> mapAttrsToList (k: v: " ${k}=${propValue v}") |> concatStringsSep "";
in
{
  inherit quote;

  action =
    name: args:
    args
    |> map (a: if isString a then quote a else toString a)
    |> (xs: [ name ] ++ xs)
    |> concatStringsSep " ";

  spawn = argv: "spawn ${concatMapStringsSep " " quote argv}";

  binds =
    attrs:
    let
      lines =
        attrs
        |> mapAttrsToList (key: b: "  ${key}${props (b.props or { })} { ${b.action}; }")
        |> concatStringsSep "\n";
    in
    ''
      binds {
      ${lines}
      }
    '';

  matchAppId = id: ''match app-id=r#"^${lib.escapeRegex id}$"#'';

  outputs =
    attrs:
    attrs
    |> mapAttrsToList (
      name: o: ''
        output ${quote name} {
          ${optionalString (o.scale != null) "scale ${toString o.scale}"}
          ${optionalString (o.mode != null) "mode ${quote o.mode}"}
          ${optionalString (
            o.position != null
          ) "position x=${toString o.position.x} y=${toString o.position.y}"}
          ${optionalString o.vrr "variable-refresh-rate on-demand=true"}
        }
      ''
    )
    |> concatStringsSep "\n";
}
