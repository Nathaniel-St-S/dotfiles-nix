{ ... }:
{
  flake.nixosModules.eww =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      home-manager.users.${username} = {
        xdg.configFile."eww/launcher/eww.yuck".text = /* yuck */ ''
          (deflisten launcher-content
            :initial "(label :class \"launcher-empty\" :text \"\" :halign \"center\")"
            "eww-launcher-listen")

          (defwidget launcher-widget []
            (eventbox :onhoverlost "eww close launcher"
              (box :orientation "v" :space-evenly false :class "launcher-container"
                (box :orientation "h" :space-evenly false :class "launcher-search-box" :spacing 8
                  (label :class "launcher-search-icon" :text "")
                  (input :class       "launcher-search-input"
                         :placeholder "Search..."
                         :onchange    "eww-launcher-search {}"
                         :onaccept    "eww-launcher-accept")
                  (button :class   "launcher-close-btn"
                          :onclick "eww close launcher"
                          ""))
                (scroll :vscroll true :hscroll false :height 350
                  (literal :content launcher-content)))))

          (defwindow launcher
            :monitor    0
            :geometry   (geometry :x "0" :y "0" :anchor "center")
            :windowtype "dock"
            :wm-ignore  true
            :focusable  true
            (launcher-widget))
        '';

        xdg.configFile."eww/launcher/eww.css".text = /* css */ ''
          .launcher-container {
            background-color: @background;
            border-radius: 8px;
            padding: 1rem;
            border: 1px solid @color8;
            min-width: 420px;
          }

          .launcher-search-box {
            background-color: @color0;
            border-radius: 6px;
            padding: .45rem .8rem;
            margin-bottom: .4rem;
          }

          .launcher-search-icon {
            font-family: "Maple Mono NF CN";
            font-size: 1em;
            color: @color4;
          }

          .launcher-search-input {
            font-family: "Rubik";
            font-size: 12px;
            color: @foreground;
            background: transparent;
            border: none;
            min-width: 370px;
          }

          .launcher-app {
            background: transparent;
            border: none;
            border-radius: 4px;
            padding: .45rem .8rem;
            margin: 1px 0;
          }

          .launcher-app:hover {
            background-color: @color0;
          }

          .launcher-app:hover label {
            color: @color4;
          }

          .launcher-app-name {
            font-family: "Rubik";
            font-size: 12px;
            color: @foreground;
          }

          .launcher-empty {
            font-family: "Rubik";
            font-size: 12px;
            color: @color8;
            padding: 1rem;
          }

          .launcher-close-btn {
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
            color: @color8;
            background: transparent;
            border: none;
            padding: .1rem .3rem;
            border-radius: 4px;
          }

          .launcher-close-btn:hover {
            color: @color1;
            background-color: @color0;
          }
        '';
      };
    };
}
