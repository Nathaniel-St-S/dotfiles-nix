_: {
  local.modules.kitty.home =
    { lib, config, ... }:
    let
      inherit (config.my.theme.fonts) mono;
    in
    lib.mkIf (config.my.defaults.terminal == "kitty") {
      programs.kitty = {
        enable = lib.mkIf (config.my.defaults.terminal == "kitty");
        enableGitIntegration = true;
        font = {
          inherit (mono) name size;
        };
        settings = {
          bold_font = "${mono.name} Bold";
          italic_font = "${mono.name} Italic";
          bold_italic_font = "${mono.name} Bold Italic";
          freetype_load_flags = "no-hinting";

          cursor_trail = 10;
          cursor_trail_decay = "0.1 0.5";
          cursor_trail_start_threshold = 0;

          scrollback_lines = 2000;
          scrollback_pager_history_size = 10;
          pixel_scroll = "yes";
          momentum_scroll = 0.96;

          tab_bar_style = "fade";

          background_blur = 1;

          notify_on_cmd_finish = "unfocused 10";
        };

        extraConfig = ''
          include ~/.config/kitty/themes/noctalia.conf
          background_opacity 0.8
        '';
      };
    };
}
