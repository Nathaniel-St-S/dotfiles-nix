_: {
  flake.modules.eww.home = {
    xdg.configFile."eww/dashboard/eww.yuck".text = /* yuck */ ''

      (defpoll NAME  :interval "5m"  :initial "kinixys"    "hostname")
      (defpoll UNAME :interval "5m"  :initial "nathaniels" "whoami")
      (defpoll ICON  :interval "5s" :initial "" "eww-ctl pfp")

      (defpoll ram-usage :interval "1s" :initial "0" "eww-ctl sysinfo mem")

      (defpoll dotw  :interval "1s" :initial "01"       `date "+%A"`)
      (defpoll day   :interval "1s" :initial "01"       `date "+%d"`)
      (defpoll month :interval "1s" :initial "01"       `date "+%m"`)
      (defpoll year  :interval "1s" :initial "1999"     `date "+%Y"`)
      (defpoll date  :interval "1s" :initial "00/00/00" `date "+%D"`)

      (defpoll albumart  :interval "5s" :initial ""                "eww-ctl music coverloc")
      (defpoll title     :interval "5s" :initial "Nothing Playing" "eww-ctl music title")
      (defpoll artist    :interval "5s" :initial "Offline"         "eww-ctl music artist")
      (defpoll playpause :interval "5s" :initial ""                "eww-ctl music statusicon")
      (defpoll songtime  :interval "1s" :initial "0"               "eww-ctl music duration")

      (defpoll quote_text   :interval "5m" :initial "Loading..." "eww-ctl quotes quote")
      (defpoll quote_author :interval "5m" :initial "..."        "eww-ctl quotes author")

      (defpoll weather-icon    :interval "10m" :initial ""             "eww-ctl weather icon")
      (defpoll weather-city    :interval "10m" :initial "New York"     "eww-ctl weather city")
      (defpoll weather-country :interval "10m" :initial "US"           "eww-ctl weather country")
      (defpoll weather-hex     :interval "10m" :initial "#A9B1D6"      "eww-ctl weather hex")
      (defpoll temperature     :interval "10m" :initial "N/A"          "eww-ctl weather temp")
      (defpoll weather-stat    :interval "10m" :initial "Loading..."   "eww-ctl weather stat")

      (defpoll uptime     :interval "60s" :initial "0m"    "eww-ctl task up")
      (defpoll cpuavg     :interval "60s" :initial "0%"    "eww-ctl task cpuavg")
      (defpoll disk-usage :interval "1h"  :initial "N/A"   "eww-ctl task disk")
      (defpoll mem-usage  :interval "30s" :initial "0 / 0" "eww-ctl task mem")
      (defpoll swap-usage :interval "30s" :initial "0 / 0" "eww-ctl task swap")

      (defwidget profile []
          (box :orientation "v"
      		 :space-evenly "false"
      		 :class "profile"
          (box :orientation "h"
      		 :space-evenly "false"
          (box :class "pfp"
            :style "background-image: url(${"'\${ICON}'"});"))
          (box :orientation "v" :space-evenly "false"
          (box :class "pfptxt" :valign "center" {NAME})
          (box :class "subpfptxt" :halign "center" {UNAME})
      		)
      	)
      )

      (defwidget radialmeter [value text ?class ?labelclass]
          (circular-progress :value value
              :class "radial ''${class}"
              :thickness 12
              :width 100
              :height 100
              (label :text text
                  :class "radial-label ''${labelclass}"
                  :limit-width 2
                  :wrap false
                  :angle 0.0)))
      (defwidget circular-brightness[]
              (box	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
      				:halign "center"
              (box 	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
                  	:class "radial-brightness-box"
      				:tooltip "Current Brightness: ''${current-brightness}%"
      (radialmeter 	:value current-brightness
                  	:text brightness-icon
                  	:labelclass "brightness-radial-label"
                  	:class "brightness-radial")
      		)
      	)
      )
      (defwidget circular-volume[]
              (box	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
      				:halign "center"
              (box 	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
                  	:class "radial-volume-box"
      				:tooltip "Current Volume: ''${current-volume}%"
      (radialmeter 	:value current-volume
                  	:text volume-icon
                  	:labelclass "volume-radial-label"
                  	:class "volume-radial")
      		)
      	)
      )
      (defwidget circular-bat[]
              (box	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
      				:halign "center"
              (box 	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
                  	:class "radial-bat-box"
      				:tooltip "Battery Capacity: ''${battery-capacity}%"
      (radialmeter 	:value battery-capacity
                  	:text battery-icon
                  	:labelclass "bat-radial-label"
                  	:class "bat-radial")
      		)
      	)
      )
      (defwidget circular-ram[]
              (box	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
      				:halign "center"
              (box 	:spacing 0
                  	:orientation "h"
                  	:space-evenly false
                  	:class "radial-ram-box"
      				:tooltip "Ram Usage: ''${ram-usage}%"
      (radialmeter 	:value ram-usage
                  	:text ""
                  	:labelclass "ram-radial-label"
                  	:class "ram-radial")
      		)
      	)
      )
      (defwidget circular-systray[]
      	(box :orientation "v"
      		 :class "systray-circular"
      		 :hexpand "true"
      		 :halign "fill"
      	(box :orientation "h" :space-evenly "false"
      	  (circular-ram)(circular-volume))
      	(box :orientation "h" :space-evenly "false"
      	  (circular-bat)(circular-brightness))
      	)
      )


      (defwidget clock []
      	(box	:class "time"
      			:orientation "v"
      			:space-evenly "false"
      			:valign "center"
      			:halign "fill"
      			:hexpand "true"
      	(box 	:orientation "h"
      			:class "date"
      			:space-evenly "false"
      			:halign "center"
      	(label	:class "hour"
      			:text "''${hour}")
      	(label	:class "separator-clock"
      			:text ":")
      	(label	:class "min"
      			:text "''${min}"))
      	(box	:orientation "h"
      			:space-evenly "false"
      			:halign "center"
      	(label	:class "day"
      			:text "''${day}")
      	(label	:class "left-seperator-date"
      			:text "/")
        (label  :class "month"
            :text "''${month}")
      	(label	:class "right-seperator-date"
      			:text "/")
        (label  :class "year"
            :text "''${year}"))
      	)
      )


      (defwidget music []
      	(box 	:class "music-player"
      			:orientation "v"
      		 	:space-evenly "false"
      		 	:halign "center"
      	(box 	:class "album_art"
      		 	:halign "center"
      		 	:valign "center"
      		 	:style "background-image: url(${"'\${albumart}'"});")
      	(box 	:orientation "v"
      		 	:space-evenly "false"
      		 	:halign "center"
      		 	:spacing 10
      	(label  :class "artist"
      		 	:limit-width 15
      		 	:halign "center"
      		 	:text artist)
       	(label  :class "song"
      		 	:limit-width 20
      		 	:halign "center"
      		 	:text title)
      	(box 	:orientation "h"
      		 	:space-evenly "false"
      			:halign "center"
      			:spacing 35
      			(button :class "btn_prev" :onclick "eww-ctl music previous" "󰙤")
      			(button :class "btn_play" :onclick "eww-ctl music toggle" playpause)
      			(button :class "btn_next" :onclick "eww-ctl music next" "󰙢"))
      	(box    :orientation "h"
      			:class "metric-player"
      			:space-evenly "false"
      			(scale  :min 0
      					:max 101
      					:active "false"
      					:value {songtime != "" ? "''${songtime}" : "0"}
      				)
      			)
      		)
      	)
      )

      (defwidget quotes []
      	(box 	:class "quote"
      		 	:orientation "h"
      			:halign "center"
      		 	:spacing 0
      		 	:space-evenly "false"
      			:height 253
      	(box 	:orientation "v"
      		 	:spacing 0
      		 	:space-evenly "false"
      	(label 	:class "quote-text"
      			:halign "center"
      			:wrap "true"
      			:text "\"''${quote_text}\"")
      	(label 	:class "quote-author"
      			:halign "center"
      			:wrap "true"
      			:text "~ ''${quote_author} ~")
      		)
      	)
      )

      (defwidget weather []
      	(box 	:class "weather"
      		 	:orientation "v"
      		 	:space-evenly "false"
      		 	:halign "center"
      	(box 	:orientation "v"
      		 	:space-evenly "false"
      	(label 	:class "weather-dotw"
      			:text "''${dotw}")
      	(box 	:class "weather-icon"
      		 	:style "color: ''${weather-hex != ''' ? weather-hex : '#A9B1D6'}" {weather-icon}))
      	(box 	:orientation "v"
      		 	:space-evenly "false"
      	(box 	:orientation "h"
      			:class "weather-stat"
      	     	:halign "center"
      	(label 	:wrap "true"
      			:limit-width 15
      			:text "''${weather-stat}"))
      	(box 	:orientation "v"
      			:space-evenly "false"
      			:halign "center"
      	(label 	:class "temperature"
      			:halign "center"
      			:limit-width 10
      			:text "''${temperature}")
      	(label 	:class "temp-region"
      			:wrap "true"
      			:limit-width 24
      			:halign "center"
      			:text "''${weather-city}, ''${weather-country}"))
      		)
      	)
      )

      (defwidget task-list[]
      	(box 	:class "task-list-box"
      			:orientation "v"
      	(box 	:class "uptime"
      		 	:orientation "h"
      		 	:space-evenly "false"
      			:spacing 20
      		(label 	:class "tasklabel-time"
      				:text "")
      		(label  :class "uptime-text"
      				:text "''${uptime} uptime"))
          (box	:class "cpu-usage"
              :orientation "h"
              :space-evenly "false"
              :spacing 20
          (label 	:class "tasklabel-cpu"
              :text "")
          (label  :class "cpu-usage-text"
              :text "''${cpuavg} avg"))
      		(box	:class "mem-usage"
      				:orientation "h"
      				:space-evenly "false"
      				:spacing 20
      		(label 	:class "tasklabel-mem"
      				:text "")
      		(label  :class "mem-usage"
      				:text "''${mem-usage} used │ (''${swap-usage} swap)"))
      		(box	:class "disk-usage"
      			:orientation "h"
      			:space-evenly "false"
      			:spacing 20
      		(label 	:class "tasklabel"
      				:text "󱛟")
      		(label  :class "disk-usage"
      				:text "''${disk-usage} free"))

      	(box	:orientation "h"
      			:space-evenly "false"
      			:class "powermenu"
      			:spacing 45
      			(button :class "poweroff"
      			:onclick "systemctl poweroff" "")
      			(button :class "reboot"
      			:onclick "systemctl reboot" "")
      			(button :class "lock"
      			:onclick "loginctl lock-session" "")
      			(button :class "exit"
      			:onclick "niri msg action quit" "")
      			(button :class "close"
      			:onclick "eww close dashboard" ""))
      	)
      )
      (defwidget task[]
      	(box :orientation "h"
      		 :space-evenly "false"
      		 :class "task"
      		 :width 548
      	(box :class "task-weather"
      		(weather))
      	(box :class "task-list"
      		(task-list))
      	)
      )

      (defwidget dashboard[]
      	(box :orientation "h"
      		 :class "dashboard"
      		 :space-evenly "false"
      	(box :orientation "v"
      		 :space-evenly "false"
      			(profile)
      			(quotes))
        	(box :orientation "v" :space-evenly "false"
        	(box :orientation "h" :space-evenly "false"
      	(box :orientation "v"
      	     :space-evenly "false"
      			(circular-systray)
      			(box :vexpand "true")
      			(clock))
          (music))
      	(task))
      	)
      )

      (defwindow dashboard
          :monitor 0
          :geometry (geometry :x "0"
                              :y "0"
                              :anchor "center")
          :windowtype "dock"
          :wm-ignore true
      (dashboard))

    '';

    xdg.configFile."eww/dashboard/eww.css".text = /* css */ ''
      .dashboard * {
          all: unset;
      }

      .dashboard {
          padding: 1rem;
      }

      .dashboard button:hover {
          color: @color4;
      }

      .dashboard .profile {
          background-color: @background;
          border-radius: 12px;
          margin: .5rem;
          padding: 3.1rem;
      }

      .dashboard .pfp {
          background-repeat: no-repeat;
          background-size: 15rem;
          background-position: center;
          min-height: 200px;
          min-width: 200px;
          border-radius: 50%;
          margin-bottom: 24px;
      }

      .dashboard .pfptxt {
          margin-top: 30px;
          color: @foreground;
          font-family: "Maple Mono NF CN";
          font-style: italic;
          font-weight: bold;
          font-size: 25px;
      }

      .dashboard .subpfptxt {
          color: @foreground;
          font-family: Comic Mono;
          margin-top: 10px;
          font-size: 23px;
      }

      .dashboard .time {
          background-color: @background;
          color: @foreground;
          margin: .5rem;
          padding: 0 8.6rem 0 8.6rem;
          border-radius: 12px;
      }

      .dashboard .hour,
      .dashboard .min,
      .dashboard .separator-clock {
          padding: 1rem 0 0 0;
          font-family: Comic Mono;
          font-weight: bold;
          font-size: 2.5em;
      }

      .dashboard .separator-clock {
          margin-top: -5px;
      }

      .dashboard .day,
      .dashboard .left-seperator-date,
      .dashboard .month,
      .dashboard .right-seperator-date,
      .dashboard .year {
          font-family: Comic Mono;
          font-size: 1.2em;
      }

      .dashboard .music-player {
          background-color: @background;
          padding: 0 1.5rem 1rem 1.5rem;
          border-radius: 12px;
          margin: .5rem;
      }

      .dashboard .album_art {
          background-size: cover;
          background-position: center;
          border-radius: 12px;
          margin: 2rem 1rem 1.5rem 1rem;
          padding: 7rem;
      }

      .dashboard .artist {
          font-family: "Maple Mono NF CN";
          font-style: italic;
          font-weight: bold;
          color: @foreground;
          font-size: 1.2em;
      }

      .dashboard .song {
          font-family: "Maple Mono NF CN";
          font-style: italic;
          font-size: 1.1em;
          color: @foreground;
          margin-top: -5px;
      }

      .dashboard .btn_prev,
      .dashboard .btn_play,
      .dashboard .btn_next {
          font-family: "Maple Mono NF CN";
      }

      .dashboard .btn_prev {
          color: @foreground;
          font-size: 2.8em;
      }

      .dashboard .btn_play {
          color: @foreground;
          font-size: 2.8em;
          font-weight: bold;
      }

      .dashboard .btn_next {
          color: @foreground;
          font-size: 2.8em;
      }

      .dashboard .metric-player scale trough highlight {
          all: unset;
          border-radius: 10px;
          background-color: @foreground;
      }

      .dashboard .metric-player scale trough {
          all: unset;
          background-color: @background;
          border: 2px solid @foreground;
          border-radius: 50px;
          min-width: 200px;
          min-height: 10px;
      }

      .dashboard .quote {
          background-color: @background;
          border-radius: 12px;
          padding: 1.5rem;
          margin: .5rem;
      }

      .dashboard .quote-text {
          font-family: Comic Mono;
          padding: 2.4rem .5rem 1rem .5rem;
          font-size: 1.2em;
          color: @foreground;
      }

      .dashboard .quote-author {
          font-family: "Pacifico";
          font-style: italic;
          font-size: 1.4em;
          color: @foreground;
          margin-top: 1.7rem;
      }

      .dashboard .systray-circular {
          font-family: "Maple Mono NF CN";
          font-size: 2em;
      }

      .dashboard .radial-ram-box,
      .dashboard .radial-bat-box,
      .dashboard .radial-volume-box,
      .dashboard .radial-brightness-box {
          font-family: "Font Awesome";
          background-color: @background;
          padding: 1.5rem 2.3rem 1.5rem 2.3rem;
          margin: .5rem;
          border-radius: 2rem 0;
      }
      
      .dashboard .radial-bat-box,
      .dashboard .radial-volume-box,
      .dashboard .radial-brightness-box {
        font-family: "Material Symbols Outlined";
      }

      .dashboard .brightness-radial,
      .dashboard .volume-radial,
      .dashboard .bat-radial,
      .dashboard .ram-radial {
          background-color: @color0;
      }

      .dashboard .brightness-radial-label,
      .dashboard .volume-radial-label,
      .dashboard .bat-radial-label,
      .dashboard .ram-radial-label {
          padding: 2.5rem;
      }

      .dashboard .brightness-radial { color: @color3; }
      .dashboard .volume-radial     { color: @color5; }
      .dashboard .bat-radial        { color: @color2; }
      .dashboard .ram-radial        { color: @color4; }

      .dashboard .weather {
          font-family: "Maple Mono NF CN";
          background-color: @color0;
          border-radius: 12px;
          padding: 2rem;
      }

      .dashboard .weather-dotw {
          font-family: Comic Mono;
          font-weight: bold;
          font-size: 1.6em;
          color: @foreground;
      }

      .dashboard .temp-region {
          font-family: Comic Mono;
          font-size: 1em;
          color: @foreground;
      }

      .dashboard .weather-icon { font-size: 4.2em; }

      .dashboard .temperature {
          font-family: Iosevka Medium;
          font-size: 1em;
          color: @foreground;
      }

      .dashboard .weather-stat {
          font-family: "Maple Mono NF CN";
          font-style: italic;
          font-size: 1.1em;
          color: @foreground;
      }

      .dashboard .task {
          background-color: @background;
          color: @foreground;
          border-radius: 12px;
          padding: 1.9rem;
          margin: .5rem;
      }

      .dashboard .task .task-list {
          margin: 0 0 0 2.5rem;
      }

      .dashboard .task-list-box {
          padding: 0 1rem 1rem 0;
      }

      .dashboard .tasklabel {
          font-family: "Maple Mono NF CN";
          font-size: 1.5em;
      }

      .dashboard .tasklabel-mem {
          font-family: "Maple Mono NF CN";
          font-size: 1.6em;
      }

      .dashboard .tasklabel-time,
      .dashboard .tasklabel-cpu {
          font-family: "Maple Mono NF CN";
          font-size: 1.3em;
          font-weight: bold;
      }

      .dashboard .uptime,
      .dashboard .cpu-usage,
      .dashboard .cpu-usage-text {
          font-family: "Maple Mono NF CN";
          font-style: italic;
          font-size: 1em;
      }

      .dashboard .mem-usage,
      .dashboard .disk-usage {
          font-family: "Maple Mono NF CN";
          font-style: italic;
          font-size: 1em;
      }

      .dashboard .powermenu {
          margin-left: 1rem;
      }

      .dashboard .powermenu .poweroff,
      .dashboard .powermenu .reboot,
      .dashboard .powermenu .close {
          font-family: "Font Awesome 5 Free";
          font-size: 1.6em;
          font-weight: bold;
      }

      .dashboard .powermenu .reboot { font-size: 1.5em; }

      .dashboard .powermenu .close {
          font-weight: normal;
          font-size: 2.1em;
      }

      .dashboard .powermenu .lock {
          font-family: "icomoon";
          font-size: 1.6em;
          font-weight: bold;
      }

      .dashboard .powermenu .exit {
          font-family: "Font Awesome 5 Free";
          font-size: 1.8em;
          font-weight: bold;
      }
    '';
  };
}
