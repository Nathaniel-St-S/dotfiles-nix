_: {
  local.modules.oh-my-posh.home =
    { pkgs, ... }:
    let
      ohmyposh-config = pkgs.writeText "ohmyposh-config.toml" /* toml */ ''
        #:schema https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/schema.json

        version = 4
        final_space = true
        console_title_template = "{{ .Shell }} in {{ .Folder }}"

        [[blocks]]
        type = "prompt"
        alignment = "left"
        newline = true

        [[blocks.segments]]
        type = "text"
        style = "plain"
        foreground = "p:grey"
        template = "╭─"

        [[blocks.segments]]
        type = "os"
        style = "plain"
        foreground = "p:blue"
        template = "{{ .Shell }} "

        [[blocks.segments]]
        type = "path"
        style = "plain"
        foreground = "p:blue"
        foreground_templates = ["{{ if not .Writable }}p:grey{{ end }}"]
        template = "{{ .Path }} "

        [blocks.segments.options]
        style = "mixed"
        folder_icon = "―"
        home_icon = "~"
        dir_length = 3
        full_length_dirs = 1

        [[blocks.segments]]
        type = "git"
        style = "plain"
        foreground = "p:grey"
        template = "{{ .HEAD }}{{ if or (.Working.Changed) (.Staging.Changed) }}*{{ end }}{{ if or (gt .Behind 0) (gt .Ahead 0) }} {{ if gt .Behind 0 }}⇣{{ end }}{{ if gt .Ahead 0 }}⇡{{ end }}{{ end }}{{ if gt .StashCount 0 }} 󱗾{{ end }} "

        [blocks.segments.options]
        branch_icon = ""
        fetch_status = true
        fetch_upstream_icon = true
        fetch_stash_count = true

        [[blocks]]
        type = "prompt"
        alignment = "right"
        filler = "·"

        [[blocks.segments]]
        type = "zig"
        style = "plain"
        foreground = "p:yellow"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "nix-shell"
        style = "plain"
        foreground = "p:cyan"
        template = "{{ if ne .Type \"unknown\" }} 󱄅 {{ .Type }}{{ end }}"

        [[blocks.segments]]
        type = "rust"
        style = "plain"
        foreground = "p:red"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "c"
        style = "plain"
        foreground = "p:blue"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "python"
        style = "plain"
        foreground = "p:grey"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }} {{ if .Venv }}{{ .Venv }}{{ end }}{{ end }}"

        [blocks.segments.options]
        display_default = false
        fetch_virtual_env = true
        display_version = true

        [[blocks.segments]]
        type = "node"
        style = "plain"
        foreground = "p:green"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "go"
        style = "plain"
        foreground = "p:cyan"
        template = " 󰟓 {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "java"
        style = "plain"
        foreground = "p:red"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "kotlin"
        style = "plain"
        foreground = "p:magenta"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "ruby"
        style = "plain"
        foreground = "p:red"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "lua"
        style = "plain"
        foreground = "p:blue"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "dotnet"
        style = "plain"
        foreground = "p:magenta"
        template = " 󰪮 {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "haskell"
        style = "plain"
        foreground = "p:magenta"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "swift"
        style = "plain"
        foreground = "p:yellow"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "php"
        style = "plain"
        foreground = "p:magenta"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "elixir"
        style = "plain"
        foreground = "p:magenta"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "dart"
        style = "plain"
        foreground = "p:blue"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "scala"
        style = "plain"
        foreground = "p:red"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "angular"
        style = "plain"
        foreground = "p:red"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "bun"
        style = "plain"
        foreground = "p:magenta"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "cmake"
        style = "plain"
        foreground = "p:blue"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "crystal"
        style = "plain"
        foreground = "p:white"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "deno"
        style = "plain"
        foreground = "p:white"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "erlang"
        style = "plain"
        foreground = "p:red"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "fsharp"
        style = "plain"
        foreground = "p:cyan"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "julia"
        style = "plain"
        foreground = "p:magenta"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "nim"
        style = "plain"
        foreground = "p:yellow"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "ocaml"
        style = "plain"
        foreground = "p:yellow"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "perl"
        style = "plain"
        foreground = "p:blue"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "r"
        style = "plain"
        foreground = "p:blue"
        template = " 󰟔 {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "v"
        style = "plain"
        foreground = "p:blue"
        template = "  {{ if .Error }}{{ .Error }}{{ else }}{{ .Full }}{{ end }}"

        [[blocks.segments]]
        type = "session"
        style = "plain"
        foreground = "p:grey"
        foreground_templates = ["{{ if .Root }}p:white{{ end }}"]
        template = "{{ if .SSHSession }} {{ .UserName }}@{{ .HostName }} {{ end }}"

        [blocks.segments.options]
        display_default = false

        [[blocks.segments]]
        type = "executiontime"
        style = "plain"
        foreground = "p:yellow"
        template = " {{ .FormattedMs }}"

        [blocks.segments.options]
        threshold = 5000
        style = "roundrock"

        [[blocks.segments]]
        type = "time"
        style = "plain"
        foreground = "p:grey"
        template = " {{ .CurrentDate | date .Format }}"

        [blocks.segments.options]
        time_format = "15:04:05"

        [[blocks]]
        type = "prompt"
        alignment = "left"
        newline = true

        [[blocks.segments]]
        type = "text"
        style = "plain"
        foreground = "p:grey"
        template = "╰─"

        [[blocks.segments]]
        type = "status"
        style = "plain"
        foreground = "p:magenta"
        foreground_templates = [
          "{{ if gt .Code 0 }}p:red{{ end }}",
          "{{ if .Root }}p:red{{ end }}"
        ]
        template = "{{ if .Root }}∾#{{ else }}∾❯{{ end }}"

        [blocks.segments.options]
        always_enabled = true

        [palette]
        grey = "242"
        red = "red"
        yellow = "yellow"
        blue = "blue"
        magenta = "magenta"
        cyan = "cyan"
        white = "white"

        [transient_prompt]
        foreground_templates = [
          "{{if gt .Code 0}}red{{end}}",
          "{{if eq .Code 0}}magenta{{end}}",
        ]
        background = "transparent"
        template = "❯ "

        [secondary_prompt]
        foreground = "magenta"
        background = "transparent"
        template = "::: "
      '';
    in
    {
      xdg.configFile."ohmyposh/config.toml".source = ohmyposh-config;

      programs.oh-my-posh = {
        enable = true;
        configFile = ohmyposh-config;
        enableZshIntegration = true;
        enableBashIntegration = true;
        enableNushellIntegration = true;
      };
    };
}
