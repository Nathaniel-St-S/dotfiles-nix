{ ... }:
{
  flake.nixosModules.eww =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      home-manager.users.${username} = {
        xdg.configFile."eww/bar/eww.yuck".text = /* yuck */ ''
          (defvar eww "eww -c $HOME/.config/eww")

          (defpoll battery          :interval "1s" "eww-battery icon")
          (defpoll wifi-icon        :interval "1s" "eww-wifi icon")
          (defpoll notif-icon       :interval "1s" "eww-notif-icon")
          (defpoll wifi-name        :interval "1s" "eww-wifi name")
          (defpoll calendar_day     :interval "10h" "date '+%d'")
          (defpoll calendar_month   :interval "10h" "eww-calendar")
          (defpoll calendar_year    :interval "10h" "date '+%Y'")

          (defvar bright false)
          (defvar volum  false)
          (defvar power  false)

          (defwidget launcher []
            (button :class "launcher_icon"
                    :onclick "eww-popup dashboard"
                    :tooltip "Dashboard"
                    ""))

          (defwidget tray []
            (systray :class "tray"
                     :orientation "v"
                     :icon-size 16
                     :spacing 4))

          (defwidget workspaces []
            (literal :content workspace))
          (deflisten workspace "eww-workspace")

          (defwidget bat []
            (box :orientation "v" :space-evenly "false"
              (label :class "bat"
                     :halign "center"
                     :text battery
                     :tooltip "Battery: ''${battery-capacity}%")))

          (defwidget wifi []
            (box :orientation "v" :tooltip wifi-name
              (button :onclick "eww-popup wifi"
                      :onrightclick   "eww-vpn-toggle"
                      :class "wifi-icon" wifi-icon)))

          (defwidget bright-widget []
            (eventbox :onhover "''${eww} update bright=true"
                      :onhoverlost "''${eww} update bright=false"
              (box :orientation "v" :space-evenly "false" :spacing 2
                (revealer :transition "slideup" :reveal bright :duration "550ms"
                  (scale :class "bribar"
                         :value current-brightness
                         :tooltip "Brightness: ''${current-brightness}%"
                         :onchange "brightnessctl set {}%"
                         :orientation "v"
                         :flipped true
                         :max 101
                         :min 0))
                (label :class "brightness-icon" :text brightness-icon))))

          (defwidget brightness-osd-widget []
            (box :class "brightness-osd-container"
                 :orientation "h"
                 :space-evenly false
                 :spacing 14
              (label :class "brightness-osd-icon" :text brightness-icon)
              (box :orientation "v"
                   :space-evenly false
                   :spacing 4
                   :hexpand true
                (label :class "brightness-osd-label"
                       :text "Brightness: ''${current-brightness}%"
                       :halign "start")
                (scale :class "brightness-osd-bar"
                       :value current-brightness
                       :orientation "h"
                       :flipped false
                       :max 101
                       :min 0
                       :active false))))

          (defwindow brightness-osd
            :monitor 0
            :geometry (geometry :x "0" :y "20px" :width "280px" :anchor "top center")
            :windowtype "dock"
            :wm-ignore true
            :focusable false
            (brightness-osd-widget))

          (defwidget volum-widget []
            (eventbox :onhover "''${eww} update volum=true"
                      :onhoverlost "''${eww} update volum=false"
              (box :orientation "v" :space-evenly "false" :spacing "2"
                (revealer :transition "slideup" :reveal volum :duration "550ms"
                  (scale :class "volbar"
                         :value current-volume
                         :orientation "v"
                         :flipped true
                         :tooltip "Volume: ''${current-volume}%"
                         :max 101
                         :min 0
                         :onchange "wpctl set-volume @DEFAULT_AUDIO_SINK@ {}%"))
                (button :onclick "eww-popup audio" :class "volume-icon" volume-icon))))

          (defwidget volume-osd-widget []
            (box :class "volume-osd-container"
                 :orientation "h"
                 :space-evenly false
                 :spacing 14
              (label :class "volume-osd-icon" :text volume-icon)
              (box :orientation "v"
                   :space-evenly false
                   :spacing 4
                   :hexpand true
                (label :class "volume-osd-label"
                       :text "Volume: ''${current-volume}%"
                       :halign "start")
                (scale :class "volume-osd-bar"
                       :value current-volume
                       :orientation "h"
                       :flipped false
                       :max 101
                       :min 0
                       :active false))))

          (defwindow volume-osd
            :monitor 0
            :geometry (geometry :x "0" :y "20px" :width "280px" :anchor "top center")
            :windowtype "dock"
            :wm-ignore true
            :focusable false
            (volume-osd-widget))

          (defwidget control []
            (box :orientation "v" :space-evenly false :class "control"
              (bat)
              (wifi)
              (bright-widget)
              (volum-widget)))

          (defwidget notif-btn []
            (box :class "notif-toggle-box" :orientation "v"
              (button :class    "notif-toggle-btn"
                      :onclick  "eww-popup notification-center"
                      :onmiddleclick  "eww-notification-dismiss-all"
                      :onrightclick "eww-dnd-toggle"
                      :tooltip  "Notifications"
                      notif-icon)))

          (defwidget notes-btn []
            (box :class "notes-toggle-box" :orientation "v"
              (button :class       "notes-toggle-btn"
                      :onclick     "eww-popup notes"
                      :onrightclick "eww-popup scratchpad"
                      :tooltip     "Notes"
                      "")))

          (defwidget bar-time []
            (box :orientation "v" :class "time" :valign "end"
              (button :onclick "eww-popup calendar" :class "time-hour" hour)
              (button :onclick "eww-popup calendar" :class "time-min" min)))

          (defwidget cal []
            (box :class "cal-box" :orientation "v"
              (box :class "cal-inner-box"
                (calendar :class "cal"
                          :day calendar_day
                          :month calendar_month
                          :year calendar_year))))

          (defwidget power-menu []
            (eventbox :onhover "''${eww} update power=true"
                      :onhoverlost "''${eww} update power=false"
              (box :orientation "v" :space-evenly "false" :vexpand "false" :class "powermenu"
                (revealer :transition "slideup" :reveal power :duration "550ms"
                  (box :orientation "v" :space-evenly "false"
                    (button :class "button-reb"  :tooltip "Reboot"      :onclick "systemctl reboot"      "")
                    (button :class "button-sus"  :tooltip "Suspend"     :onclick "systemctl suspend"     "")
                    (button :class "button-lock" :tooltip "Lock Screen" :onclick "loginctl lock-session" "")
                    (button :class "button-quit" :tooltip "Logout"      :onclick "niri msg action quit"  "")))
                (button :class "button-off" :tooltip "Shutdown" :onclick "systemctl poweroff" ""))))

          (defwidget bar-top []
            (box :orientation "v" :space-evenly "false" :valign "start"
              (launcher)
              (tray)
              (workspaces)))

          (defwidget bar-end []
            (box :orientation "v" :space-evenly false :valign "end" :spacing 5
              (control)
              (notif-btn)
              (notes-btn)
              (bar-time)
              (power-menu)))

          (defwidget bar []
            (box :class "eww_bar"
                 :orientation "v"
                 :vexpand "false"
                 :hexpand "false"
              (bar-top)
              (bar-end)))

          (defwindow bar
            :monitor 0
            :geometry (geometry :x "0"
                                :y "0"
                                :width "10px"
                                :height "100%"
                                :anchor "center right")
            :stacking "overlay"
            :exclusive true
            :focusable false
            (bar))

          (defwindow calendar
            :monitor 0
            :geometry (geometry :x "30px"
                                :y "5%"
                                :width "270px"
                                :height "60px"
                                :anchor "bottom right")
            :stacking "fg"
            :focusable false
            (cal))

        '';

        xdg.configFile."eww/bar/eww.css".text = /* css */ ''
          * { all: unset; }

          .eww_bar {
            background-color: @background;
            padding: .2rem;
            border-radius: 10px;
            margin: 2px;
          }

          .launcher_icon {
            font-family: "Maple Mono NF CN";
            font-size: 1.7em;
            color: @color6;
            padding: .3rem .7rem .3rem 0;
          }

          .tray {
            padding: 0 0 .5rem 0;
          }

          .works {
            padding: .2rem .4rem .2rem .4rem;
            background-color: @color0;
            border-radius: 5px;
          }

          .ws-btn {
            background: transparent;
            padding: 0;
            margin: 0;
            border: none;
          }

          @keyframes dot-focused {
            from { min-height: 6px;  background-color: @color8;     border-radius: 50px; }
            to   { min-height: 22px; background-color: @foreground; border-radius: 12px; }
          }

          .empty {
            background-color: @color8;
            border-radius: 50px;
            min-width: 6px;
            min-height: 6px;
            margin: 4px 0;
          }

          .occupied {
            background-color: @color5;
            border-radius: 50px;
            min-width: 8px;
            min-height: 8px;
            margin: 3px 0;
          }

          .focused {
            background-color: @foreground;
            border-radius: 12px;
            min-width: 6px;
            min-height: 22px;
            margin: 3px 0;
            animation: dot-focused 500ms ease-out forwards;
          }

          .control {
            padding: .5rem;
            font-size: 1em;
            font-family: "Material Icons";
            background-color: @color0;
            border-radius: 5px;
          }

          .bat {
            font-family: "Material Symbols Outlined";
            font-style: normal;
            font-weight: 400;
            font-size: 1.6em;
            color: @color4;
          }

          .wifi-icon {
            font-family: "Material Symbols Outlined";
            font-size: 1.3em;
            margin-bottom: .2rem;
            color: @color5;
          }

          .brightness-icon {
            font-family: "Material Symbols Outlined";
            font-style: normal;
            font-weight: 400;
            font-size: 1.3em;
            margin: .2rem 0 .2rem 0;
            color: @color3;
          }

          .volume-icon {
            font-family: "Material Symbols Outlined";
            font-style: normal;
            font-weight: 400;
            font-size: 1.3em;
            margin: .2rem 0 .2rem 0;
            color: @color2;
          }

          scale trough {
            all: unset;
            background-color: @background;
            border-radius: 5px;
            min-height: 80px;
            min-width: 10px;
            margin: .3rem 0 .3rem 0;
          }

          .bribar trough highlight {
            background-color: @color3;
            border-radius: 5px;
          }

          .volbar trough highlight {
            background-color: @color2;
            border-radius: 5px;
          }

          .notif-toggle-btn {
            font-family: "Material Symbols Outlined";
            font-size: 1.2em;
            color: @color5;
            background-color: @color0;
            border-radius: 5px;
            border: none;
          }

          .notif-toggle-btn:hover {
            color: @foreground;
          }

          .time {
            font-family: "Comic Mono";
            font-weight: bold;
            font-size: 1em;
            background-color: @color0;
            color: @foreground;
            border-radius: 5px;
            padding: .7rem 0 .5rem 0;
            margin: .5rem 0 .5rem 0;
          }

          .cal-box {
            background-color: @color0;
            border-radius: 12px;
            font-family: "Comic Mono";
            font-size: 1em;
            font-weight: bold;
          }

          .cal-inner-box {
            padding: 1rem 1rem .2rem;
          }

          .cal {
            padding: .8rem .25rem 0rem;
            margin-left: 10px;
          }

          calendar:selected      { color: @color4; }
          calendar.header        { color: @color4; font-weight: bold; }
          calendar.button        { color: @color5; }
          calendar.highlight     { color: @color5; font-weight: bold; }
          calendar:indeterminate { color: @background; }

          .powermenu {
            font-family: "icomoon";
            font-size: 1em;
            font-weight: bold;
          }

          .button-off  { margin-bottom: .5rem; color: @color1; padding: .5rem .2rem .3rem .2rem; }
          .button-reb  { color: @color3; padding: .5rem .2rem .3rem .2rem; }
          .button-sus  { color: @color4; padding: .5rem .2rem .3rem .2rem; }
          .button-quit { color: @color5; padding: .5rem .2rem .3rem .2rem; }
          .button-lock { color: @color4; padding: .5rem .2rem .3rem .2rem; }

          tooltip {
            background-color: @color0;
            border-radius: 6px;
            padding: 4px 8px;
            border: 1px solid @color8;
          }

          tooltip label {
            color: @foreground;
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
          }

          .popup-box {
            background-color: @color0;
            border-radius: 8px;
            padding: .4rem;
            border: 1px solid @color8;
          }

          .brightness-osd-container {
            background-color: @color0;
            border-radius: 12px;
            padding: .8rem 1.2rem;
            border: 1px solid @color8;
          }

          .brightness-osd-icon {
            font-family: "Material Symbols Outlined";
            font-style: normal;
            font-weight: 400;
            font-size: 1.8em;
            color: @color3;
          }

          .brightness-osd-label {
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
            color: @foreground;
          }

          .brightness-osd-bar trough {
            all: unset;
            background-color: @background;
            border-radius: 5px;
            min-height: 8px;
            min-width: 180px;
          }

          .brightness-osd-bar trough highlight {
            background-color: @color3;
            border-radius: 5px;
          }

          .volume-osd-container {
            background-color: @color0;
            border-radius: 12px;
            padding: .8rem 1.2rem;
            border: 1px solid @color8;
          }

          .volume-osd-icon {
            font-family: "Material Symbols Outlined";
            font-style: normal;
            font-weight: 400;
            font-size: 1.8em;
            color: @color2;
          }

          .volume-osd-label {
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
            color: @foreground;
          }

          .volume-osd-bar trough {
            all: unset;
            background-color: @background;
            border-radius: 5px;
            min-height: 8px;
            min-width: 180px;
          }

          .volume-osd-bar trough highlight {
            background-color: @color2;
            border-radius: 5px;
          }
        '';
      };
    };
}
