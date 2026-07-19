_: {
  flake.modules.mpv.home = {
    xdg.configFile."mpv/script-opts/copy_timestamp.conf".text = /* ini */ ''
      clipboard_command=wl-copy
    '';
  };
}
