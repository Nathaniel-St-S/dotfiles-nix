{ ... }:
{
  flake.homeManagerModules.env =
    { lib, pkgs, ... }:
    {
      options.colors.onReload = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };

      config = {
        home = {
          sessionPath = [
            "$XDG_DATA_HOME/cargo/bin"
            "$XDG_DATA_HOME/go/bin"
            "$XDG_DATA_HOME/npm/bin"
          ];
          sessionVariables = {
            CARGO_HOME = "$XDG_DATA_HOME/cargo";
            RUSTUP_HOME = "$XDG_DATA_HOME/rustup";
            GOPATH = "$XDG_DATA_HOME/go";
            GOCACHE = "$XDG_CACHE_HOME/go-build";
            GOMODCACHE = "$XDG_CACHE_HOME/go-mod";
            PIP_CACHE_DIR = "$XDG_CACHE_HOME/pip";
            PIP_CONFIG_FILE = "$XDG_CONFIG_HOME/pip/pip.conf";
            PIPX_HOME = "$XDG_DATA_HOME/pipx";
            PIPX_BIN_DIR = "$XDG_DATA_HOME/pipx/bin";
            NPM_CONFIG_INIT_MODULE = "$XDG_CONFIG_HOME/npm/config/npm-init.js";
            NPM_CONFIG_PREFIX = "$XDG_DATA_HOME/npm";
            NPM_CONFIG_CACHE = "$XDG_CACHE_HOME/npm";
            NPM_CONFIG_TMP = "$XDG_RUNTIME_DIR/npm";
            GNUPGHOME = "$XDG_DATA_HOME/gnupg";
            WINEPREFIX = "$XDG_DATA_HOME/wine";
            DOTNET_CLI_HOME = "$XDG_DATA_HOME/dotnet";
            PULSE_COOKIE = "$XDG_CACHE_HOME/pulse/cookie";
            _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java";
            XCOMPOSECACHE = "$XDG_CACHE_HOME/compose";
            XCURSOR_PATH = "$XDG_DATA_HOME/icons:${pkgs.bibata-cursors}/share/icons";
            XCURSOR_THEME = "Bibata-Modern-Ice";
            XCURSOR_SIZE = "24";
            EDITOR = "nvim";
            VISUAL = "nvim";
            SUDO_EDITOR = "nvim";
            BROWSER = "zen-beta";
            SHELL = "${pkgs.zsh}/bin/zsh";
          };
        };
      };
    };
}
