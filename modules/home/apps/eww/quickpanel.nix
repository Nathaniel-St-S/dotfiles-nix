_: {
  flake.modules.eww.home = {
    xdg.configFile = {
      "eww/quickpanel/eww.yuck".text = /* yuck */ ''
        (defpoll qp-hour       :interval "10s" "date +%H")
        (defpoll qp-min        :interval "10s" "date +%M")
        (defpoll qp-day-name   :interval "1h"  "date +%A")
        (defpoll qp-day-num    :interval "1h"  "date +%d")
        (defpoll qp-month      :interval "1h"  "date +%b")

        (defpoll qp-cover      :interval "5s" "eww-ctl music coverloc")
        (defpoll qp-title      :interval "5s" "eww-ctl music title")
        (defpoll qp-playpause  :interval "5s" "eww-ctl music statusicon")

        (defpoll qp-weather-icon :interval "10m" "eww-ctl weather icon")
        (defpoll qp-weather-stat :interval "10m" "eww-ctl weather stat")
        (defpoll qp-temp         :interval "10m" "eww-ctl weather temp")

        (defwidget qp-player []
          (box :orientation "h" :space-evenly "false" :class "musicbox"
            (box :class "musicart" :style "background-image: url(${"'\${qp-cover}'"});")
            (box :class "musicstuff" :orientation "v" :space-evenly "false"
              (label :class "musicinfo" :halign "start" :limit-width 20 :wrap "false" :text qp-title)
              (box :orientation "h" :halign "center" :class "musicbtn" :space-evenly "true"
                (button :onclick "eww-ctl music previous" "")
                (button :class "pause-play" :onclick "eww-ctl music toggle" qp-playpause)
                (button :onclick "eww-ctl music next" "")))))

        (defwidget qp-smol-calendar []
          (box :orientation "v" :space-evenly "false" :class "smolcal"
            (box :class "number_day" qp-day-num)
            (box :class "month" qp-month)))

        (defwidget qp-time []
          (box :orientation "v" :space-evenly "false" :class "timebox"
            (box :orientation "h" :class "time" :space-evenly "true" :spacing 12
              (box :class "hour" qp-hour)
              (box :class "minute" qp-min))
            (box :class "day" qp-day-name)))

        (defwidget qp-weather []
          (box :orientation "v" :space-evenly "false" :class "weatherbox" :hexpand "true"
            (box :orientation "h" :space-evenly "false"
              (box :class "weather-icon" qp-weather-icon)
              (box :class "temperature" qp-temp))
            (box :class "weather-stat" qp-weather-stat)))

        (defwidget qp-sliders []
          (box :orientation "v" :space-evenly "false" :class "sliders"
            (box :orientation "h" :class "slider-vol" :space-evenly "false"
              (box :class "label-vol" volume-icon)
              (scale :min 0 :max 101 :value current-volume
                :onchange "wpctl set-volume @DEFAULT_AUDIO_SINK@ {}%"))
            (box :orientation "h" :class "slider-bright" :space-evenly "false"
              (box :class "label-bright" brightness-icon)
              (scale :min 0 :max 101 :value current-brightness
                :onchange "brightnessctl set {}%"))
            (box :orientation "h" :class "slider-ram" :space-evenly "false"
              (box :class "label-ram" "")
              (scale :min 0 :active "false" :max 101 :value ram-usage))
            (box :orientation "h" :class "slider-battery" :space-evenly "false"
              (box :class "label-battery" battery-icon)
              (scale :min 0 :active "false" :max 101 :value battery-capacity))))

        (defwidget qp-sys []
          (box :orientation "v" :space-evenly "false" :class "sysbox"
            (button :class "search" :onclick "niri msg action spawn -- rofi -show drun" " Search...")
            (box :orientation "h" :halign "center" :class "sysbtn" :space-evenly "true" :spacing 5
              (button :class "shutdown" :onclick "systemctl poweroff" :timeout "60s" "")
              (button :class "reboot" :onclick "systemctl reboot" :timeout "60s" "")
              (button :class "lock" :onclick "loginctl lock-session" :timeout "60s" "")
              (button :class "suspend" :onclick "systemctl suspend" :timeout "60s" "")
              (button :class "logout" :onclick "niri msg action quit" :timeout "60s" ""))))

        (defwidget quickpanel []
          (box :orientation "v"
               :class "quickpanel"
               :space-evenly "false"
            (box :orientation "h" :space-evenly "false"
              (qp-smol-calendar)
              (qp-weather))
            (qp-time)
            (qp-player)
            (qp-sliders)
            (qp-sys)))

        (defwindow quickpanel
            :monitor 0
            :geometry (geometry :x "20px"
                                :y "20px"
                                :width "300px"
                                :height "760px"
                                :anchor "top left")
            :windowtype "dock"
            :wm-ignore true
        (quickpanel))
      '';

      "eww/quickpanel/eww.css".text = /* css */ ''
        .quickpanel * {
          all: unset;
        }
        .quickpanel {
          color: @foreground;
          font-family: "Maple Mono NF CN";
          padding: 1rem;
        }

        .quickpanel .smolcal, .quickpanel .weatherbox, .quickpanel .timebox,
        .quickpanel .musicbox, .quickpanel .sliders, .quickpanel .sysbox {
          background-color: @background;
          border-radius: 12px;
          margin: .5rem;
          padding: 1rem;
        }
        .quickpanel button {
          all: unset;
          background-color: @background;
          padding: 10px;
        }

        .quickpanel .sysbtn {
          font-family: "icomoon";
          font-size: 1em;
          font-weight: bold;
        }

        .quickpanel .search {
          font-family: "Maple Mono NF CN";
        }

        .quickpanel .sliders {
          font-family: "Material Symbols Outlined";
        }

        .quickpanel .musicart {
          background-size: cover;
          background-position: center;
          border-radius: 6px;
          min-height: 90px;
          min-width: 90px;
          margin: 15px 5px 15px 15px;
        }
        .quickpanel .musicinfo {
          font-size: 15px;
          margin-top: 25px;
          margin-left: 5px;
          font-weight: bold;
          border-radius: 10px;
          min-width: 40px;
          color: @foreground;
        }
        .quickpanel .musicbtn { padding-left: 30px; padding-top: 8px; padding-bottom: 5px; }
        .quickpanel .musicbtn button { font-size: 24px; padding-right: 30px; color: @foreground; }
        .quickpanel .musicbtn button:hover { color: @color1; }
        .quickpanel .pause-play { color: @color1; }
        .quickpanel .pause-play:hover { color: @foreground; }

        .quickpanel .sliders scale trough {
          all: unset;
          background-color: @color8;
          border-radius: 50px;
          min-height: 5px;
        }
        .quickpanel .sliders slider { all: unset; color: @foreground; }

        .quickpanel .number_day {
          padding-top: 10px;
          font-size: 35px;
          color: @color1;
        }
        .quickpanel .month { font-weight: 900; font-size: 20px; margin-top: 14px; color: @foreground; }

        .quickpanel .weather-icon {
          font-size: 60px;
          margin: 0px 0px 0px 10px;
        }
        .quickpanel .weather-stat {
          font-size: 20px;
          padding-top: 10px;
          font-weight: bold;
          color: @color1;
        }
        .quickpanel .temperature {
          font-size: 30px;
          font-weight: 900;
          margin-left: 48px;
          color: @foreground;
        }

        .quickpanel .time { margin: 20px 65px 0px 65px; font-size: 60px; }
        .quickpanel .minute { color: @color1; }
        .quickpanel .day { font-size: 16px; font-weight: bold; color: @color2; }

        .quickpanel .slider-vol scale trough highlight     { all: unset; background-color: @color5; color: @background; border-radius: 10px; }
        .quickpanel .slider-bright scale trough highlight  { all: unset; background-color: @color4; color: @background; border-radius: 10px; }
        .quickpanel .slider-ram scale trough highlight     { all: unset; background-color: @color1; color: @background; border-radius: 10px; }
        .quickpanel .slider-battery scale trough highlight { all: unset; background-color: @color2; color: @background; border-radius: 10px; }

        .quickpanel .slider-vol scale trough, .quickpanel .slider-bright scale trough,
        .quickpanel .slider-ram scale trough, .quickpanel .slider-battery scale trough {
          all: unset;
          background-color: @color8;
          border-radius: 50px;
          min-height: 5px;
          min-width: 240px;
          margin-top: 10px;
        }

        .quickpanel .label-battery, .quickpanel .label-bright,
        .quickpanel .label-ram, .quickpanel .label-vol {
          margin-top: 10px;
          margin-left: 12px;
          font-size: 25px;
        }
        .quickpanel .label-bright { color: @color4; }
        .quickpanel .label-ram { color: @color1; }
        .quickpanel .label-battery { color: @color2; }
        .quickpanel .label-vol { color: @color5; }

        .quickpanel .search {
          border-radius: 12px;
          background-color: @color0;
          border: 1px solid @color8;
          margin: 20px 30px 20px 30px;
          color: @foreground;
        }
        .quickpanel .search:hover { color: @color1; }

        .quickpanel .sysbtn button { font-size: 30px; }
        .quickpanel .shutdown { color: @color1; }
        .quickpanel .shutdown:hover { color: @foreground; }
        .quickpanel .reboot { color: @color4; }
        .quickpanel .reboot:hover { color: @color1; }
        .quickpanel .lock { color: @foreground; }
        .quickpanel .lock:hover { color: @color1; }
        .quickpanel .suspend { color: @color5; }
        .quickpanel .suspend:hover { color: @color1; }
        .quickpanel .logout { color: @color2; }
        .quickpanel .logout:hover { color: @color1; }
      '';
    };
  };
}
