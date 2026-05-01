{ ... }:
{
  flake.homeManagerModules.kitty =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        kitty
        pywal
      ];

      programs.kitty = {
        enable = true;
        enableGitIntegration = true;
        font = {
          name = "Maple Mono NF";
          size = 15.0;
        };
        settings = {
          bold_font = "Maple Mono NF Bold";
          italic_font = "Maple Mono NF Italic";
          bold_italic_font = "Maple Mono NF Bold Italic";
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
          include ~/.cache/wal/colors-kitty.conf
          background_opacity 0.8
        '';
      };
    };
}
