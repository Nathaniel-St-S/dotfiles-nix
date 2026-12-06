_: {
  local.modules.sessionVars.home = { pkgs, config, ... }: {
    config.home = {
      sessionPath = [
        "${config.xdg.dataHome}/cargo/bin"
        "${config.xdg.dataHome}/go/bin"
        "${config.xdg.dataHome}/npm/bin"
        "${config.xdg.dataHome}/pipx/bin"
        "${config.home.homeDirectory}/.local/bin"
      ];
      sessionVariables = {
        NIXOS_OZONE_WL = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
        LIBVIRT_DEFAULT_URI = "qemu:///system";
        MOZ_ENABLE_WAYLAND = "1";
        QT_QPA_PLATFORM = "wayland";
        SDL_VIDEODRIVER = "wayland";
        CLUTTER_BACKEND = "wayland";

        CARGO_HOME = "${config.xdg.dataHome}/cargo";
        RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
        GOPATH = "${config.xdg.dataHome}/go";
        GOCACHE = "${config.xdg.cacheHome}/go-build";
        GOMODCACHE = "${config.xdg.cacheHome}/go-mod";

        PIP_CACHE_DIR = "${config.xdg.cacheHome}/pip";
        PIP_CONFIG_FILE = "${config.xdg.configHome}/pip/pip.conf";
        PIPX_HOME = "${config.xdg.dataHome}/pipx";
        PIPX_BIN_DIR = "${config.xdg.dataHome}/pipx/bin";

        NPM_CONFIG_INIT_MODULE = "${config.xdg.configHome}/npm/config/npm-init.js";
        NPM_CONFIG_PREFIX = "${config.xdg.dataHome}/npm";
        NPM_CONFIG_CACHE = "${config.xdg.cacheHome}/npm";
        NPM_CONFIG_TMP = "/tmp/npm";

        GNUPGHOME = "${config.xdg.dataHome}/gnupg";
        WINEPREFIX = "${config.xdg.dataHome}/wine";
        DOTNET_CLI_HOME = "${config.xdg.dataHome}/dotnet";
        PULSE_COOKIE = "${config.xdg.cacheHome}/pulse/cookie";
        _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${config.xdg.configHome}/java";
        XCOMPOSECACHE = "${config.xdg.cacheHome}/compose";

        GTK2_RC_FILES = "${config.xdg.configHome}/gtk-2.0/gtkrc";
        _ZO_DATA_DIR = "${config.xdg.dataHome}/zoxide";
        BAT_THEME = "ansi";

        XCURSOR_PATH = "${config.xdg.dataHome}/icons:${config.my.theme.cursor.package}/share/icons";
        XCURSOR_THEME = config.my.theme.cursor.name;
        XCURSOR_SIZE = toString config.my.theme.cursor.size;

        EDITOR = "nvim";
        VISUAL = "nvim";
        SUDO_EDITOR = "nvim";
        SHELL = "${pkgs.zsh}/bin/zsh";
      };
    };
  };
}
