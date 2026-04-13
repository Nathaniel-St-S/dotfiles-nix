{ ... }:
{
  flake.nixosModules.eww =
    { config, ... }:
    {

      home-manager.users.${config.my.username} = {
        xdg.configFile."eww/notifications/eww.yuck".text = /* yuck */ ''
          (deflisten notification-popup-content
            :initial "(box)"
            "eww-notification-popup-listen")

          (deflisten notification-center-content
            :initial "(label :class 'notification-empty' :text 'No notifications' :halign 'center' :valign 'center')"
            "eww-notification-center-listen")

          (defwidget notification-popup-widget []
            (box :class "notification-popup-outer" :orientation "v" :space-evenly false
              (literal :content notification-popup-content)))

          (defwidget notification-center-widget []
            (box :class "notification-center-container" :orientation "v" :space-evenly false
              (box :class "notification-center-header" :orientation "h" :space-evenly false :spacing 8
                (label :class "notification-center-title" :text "  Notifications")
                (box :hexpand true)
                (button :class "notification-center-clear" :onclick "eww-notification-dismiss-all" "Clear All")
                (button :class "notification-center-close" :onclick "eww close notification-center" "x"))
              (scroll :vscroll true :hscroll false :height 520
                (literal :content notification-center-content))))

          (defwindow notification-popup
            :monitor    0
            :geometry   (geometry :x "16px" :y "16px" :anchor "top right")
            :windowtype "dock"
            :wm-ignore  true
            :focusable  false
            (notification-popup-widget))

          (defwindow notification-center
            :monitor    0
            :geometry   (geometry :x "16px" :y "24px" :anchor "top right")
            :windowtype "dock"
            :wm-ignore  true
            :focusable  false
            (notification-center-widget))
        '';

        xdg.configFile."eww/notifications/eww.css".text = /* css */ ''
          .notification-popup-outer {
            background: transparent;
          }

          .notification-popup-item {
            background-color: @background;
            border-radius: 10px;
            border-left: 3px solid @color4;
            padding: 11px 16px;
            min-width: 340px;
            margin: 0px;
          }

          .notification-popup-low {
            border-left-color: @color8;
          }

          .notification-popup-normal {
            border-left-color: @color4;
          }

          .notification-popup-critical {
            border-left-color: @color1;
            background-color: @color0;
          }

          .notification-popup-app {
            font-family: "Maple Mono NF CN";
            font-size: 0.8em;
            color: @color4;
          }

          .notification-popup-dismiss {
            font-family: "Maple Mono NF CN";
            font-size: 0.8em;
            color: @color8;
            background: transparent;
            border: none;
            padding: 0px 3px;
            border-radius: 4px;
          }

          .notification-popup-dismiss:hover {
            color: @color1;
          }

          .notification-popup-summary {
            font-family: "Rubik";
            font-size: 13px;
            font-weight: 600;
            color: @foreground;
          }

          .notification-popup-body {
            font-family: "Rubik";
            font-size: 12px;
            color: @color8;
          }

          .notification-center-container {
            background-color: @background;
            border-radius: 12px;
            border: 1px solid @color8;
            padding: 16px;
            min-width: 380px;
          }

          .notification-center-header {
            margin-bottom: 11px;
          }

          .notification-center-title {
            font-family: "Maple Mono NF CN";
            font-size: 1em;
            color: @color4;
          }

          .notification-center-clear {
            font-family: "Maple Mono NF CN";
            font-size: 0.8em;
            color: @color8;
            background: transparent;
            border: none;
            padding: 2px 8px;
            border-radius: 4px;
          }

          .notification-center-clear:hover {
            color: @color1;
            background-color: @color0;
          }

          .notification-center-close {
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
            color: @color8;
            background: transparent;
            border: none;
            padding: 2px 6px;
            border-radius: 4px;
          }

          .notification-center-close:hover {
            color: @color1;
            background-color: @color0;
          }

          .notification-list {
            padding: 3px 0px;
          }

          .notification-item {
            background-color: @color0;
            border-radius: 8px;
            border-left: 3px solid @color4;
            padding: 10px 13px;
          }

          .notification-low {
            border-left-color: @color8;
          }

          .notification-normal {
            border-left-color: @color4;
          }

          .notification-critical {
            border-left-color: @color1;
          }

          .notification-app {
            font-family: "Maple Mono NF CN";
            font-size: 0.78em;
            color: @color4;
          }

          .notification-time {
            font-family: "Maple Mono NF CN";
            font-size: 0.75em;
            color: @color8;
          }

          .notification-dismiss-btn {
            font-family: "Maple Mono NF CN";
            font-size: 0.78em;
            color: @color8;
            background: transparent;
            border: none;
            padding: 0px 3px;
            border-radius: 4px;
          }

          .notification-dismiss-btn:hover {
            color: @color1;
          }

          .notification-summary {
            font-family: "Rubik";
            font-size: 12px;
            font-weight: 600;
            color: @foreground;
          }

          .notification-body {
            font-family: "Rubik";
            font-size: 11px;
            color: @color8;
          }

          .notification-empty {
            font-family: "Maple Mono NF CN";
            font-size: 1em;
            color: @color8;
            padding: 32px;
          }
        '';
      };
    };
}
