_: {
  flake.modules.carapace.home =
    { lib, ... }:
    {
      programs.carapace = {
        enable = true;
        enableZshIntegration = true;
        enableNushellIntegration = false;
      };

      programs.nushell = {
        environmentVariables.CARAPACE_BRIDGES = "zsh,fish,bash";

        extraConfig = lib.mkAfter /* nu */ ''
          let carapace_completer = {|place|
            let spans = $place.command
            let cmd = ($spans | first | str trim --left --char '^')
            let alias = (scope aliases | where name == $cmd | get -o 0.expansion)
            let spans = if $alias != null {
              ($alias | split row ' ' | append ($spans | skip 1))
            } else {
              $spans | update 0 $cmd
            }
            carapace $spans.0 nushell ...$spans | from json
          }

          $env.config.completions.external = {
            enable:      true
            max_results: 100
            completer:   $carapace_completer
          }
        '';
      };
    };
}
