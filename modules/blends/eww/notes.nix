{ ... }:
{
  flake.nixosModules.eww =
    { config, ... }:
    let
      username = config.my.username;
    in
    {

      home-manager.users.${username} = {
        xdg.configFile."eww/notes/eww.yuck".text = /* yuck */ ''
          (deflisten notes-content
            :initial "(label :class 'notes-empty' :text 'Loading...' :halign 'center')"
            "eww-notes-listen")

          (defvar notes-mode "")

          (defwidget notes-panel []
            (box :class "notes-panel-container" :orientation "v" :space-evenly false :spacing 0

              (box :class "notes-header" :orientation "h" :space-evenly false :spacing 6
                (label :class "notes-title" :text "  Notes" :halign "start" :hexpand true)
                (button :class "notes-action-btn notes-new-note-btn"
                        :tooltip "New Note"
                        :onclick "eww-notes-set-target \"$HOME/Documents/Notes\" && eww update notes-mode=note"
                        "＋ Note")
                (button :class "notes-action-btn notes-new-group-btn"
                        :tooltip "Folder to organise related notes"
                        :onclick "eww-notes-set-target \"$HOME/Documents/Notes\" && eww update notes-mode=group"
                        " Group")
                (button :class "notes-action-btn notes-close-btn"
                        :onclick "eww close notes"
                        "x"))

              (revealer :transition "slidedown" :reveal {notes-mode != ""} :duration "180ms"
                (box :class "notes-new-row" :orientation "h" :space-evenly false :spacing 6
                  (label :class "notes-new-label"
                         :text {notes-mode == "note" ? "Note name:" : "Group name:"}
                         :halign "start")
                  (input :class "notes-new-input"
                         :placeholder {notes-mode == "note" ? "e.g. meeting notes..." : "e.g. Work, Personal..."}
                         :onaccept {notes-mode == "note"
                                     ? "eww-notes-new-named {} && eww update notes-mode='''"
                                     : "eww-notes-new-group-named {} && eww update notes-mode='''"}
                         :hexpand true)
                  (button :class "notes-action-btn"
                          :onclick "eww update notes-mode='''"
                          "✕")))

              (scroll :vscroll true :hscroll false :height 280
                (literal :content notes-content))))

          (defwindow notes
            :monitor    0
            :geometry   (geometry :x "16px" :y "616px" :anchor "top right")
            :windowtype "dock"
            :wm-ignore  true
            :focusable  true
            (notes-panel))


          (defvar scratchpad-idx-display "1")

          (deflisten scratchpad-content
            :initial ""
            "eww-scratchpad-listen")

          (defwidget scratchpad-widget []
            (box :class "scratchpad-container" :orientation "v" :space-evenly false :spacing 0

              (box :class "scratchpad-nav" :orientation "h" :space-evenly false :spacing 4

                (box :orientation "h" :space-evenly false :spacing 2
                  (button :class "scratchpad-arrow-btn"
                          :tooltip "Previous scratchpad"
                          :onclick "eww-scratchpad-prev"
                          "←")
                  (input  :class "scratchpad-idx-input"
                          :value "''${scratchpad-idx-display}"
                          :onaccept "eww-scratchpad-goto {}")
                  (button :class "scratchpad-arrow-btn"
                          :tooltip "Next scratchpad"
                          :onclick "eww-scratchpad-next"
                          "→"))

                (box :hexpand true)

                (button :class "scratchpad-nav-btn scratchpad-new-btn"
                        :tooltip "New scratchpad"
                        :onclick "eww-scratchpad-new"
                        "+")
                (button :class "scratchpad-nav-btn scratchpad-close-btn"
                        :tooltip "Close"
                        :onclick "eww close scratchpad"
                        "x"))

              (scroll :vscroll true :hscroll false :height 300
                (label :class "scratchpad-content"
                       :text {scratchpad-content == "" ? "Empty — click Edit to start writing" : scratchpad-content}
                       :halign "start"
                       :valign "start"
                       :wrap true
                       :xalign 0.0))

              (box :orientation "h" :space-evenly false :spacing 8 :class "scratchpad-actions"
                (button :class "scratchpad-edit-btn" :hexpand true
                        :onclick "eww close scratchpad && eww-scratchpad-edit"
                        "✏  Edit in nvim")
                (button :class "scratchpad-delete-btn"
                        :tooltip "Delete this scratchpad"
                        :onclick "eww-scratchpad-delete"
                        "🗑  Delete"))))

          (defwindow scratchpad
            :monitor    0
            :geometry   (geometry :x "0" :y "0" :width "600px" :height "440px" :anchor "center")
            :windowtype "dock"
            :wm-ignore  true
            :focusable  true
            (scratchpad-widget))
        '';

        xdg.configFile."eww/notes/eww.css".text = /* css */ ''
          .notes-panel-container {
            background-color: @background;
            border-radius: 12px;
            border: 1px solid @color8;
            padding: 14px;
            min-width: 340px;
          }

          .notes-header {
            margin-bottom: 8px;
          }

          .notes-title {
            font-family: "Material Symbols Outlined";
            font-style: normal;
            font-weight: 400;
            font-size: 1em;
            color: @color4;
          }

          .notes-action-btn {
            font-family: "Maple Mono NF CN";
            font-size: 0.85em;
            color: @color8;
            background: transparent;
            border: none;
            padding: 2px 6px;
            border-radius: 4px;
          }

          .notes-action-btn:hover {
            color: @color4;
            background-color: @color0;
          }

          .notes-close-btn:hover { color: @color1; }

          .notes-new-row {
            margin-bottom: 8px;
            padding: 6px;
            background-color: @color0;
            border-radius: 6px;
          }

          .notes-new-label {
            font-family: "Maple Mono NF CN";
            font-size: 0.85em;
            color: @color5;
          }

          .notes-new-input {
            font-family: "Rubik";
            font-size: 12px;
            color: @foreground;
            background: transparent;
            border: none;
            border-bottom: 1px solid @color8;
            padding: 2px 4px;
          }

          .note-item {
            padding: 5px 6px;
            border-radius: 4px;
          }

          .note-item:hover { background-color: @color0; }

          .note-grouped { padding-left: 20px; }

          .note-open-btn {
            background: transparent;
            border: none;
            padding: 0;
          }

          .note-open-btn:hover label { color: @color4; }

          .note-name {
            font-family: "Rubik";
            font-size: 12px;
            color: @foreground;
          }

          .note-group {
            margin-top: 6px;
            border-left: 2px solid @color5;
            padding-left: 4px;
          }

          .note-group-header {
            padding: 4px 6px;
            border-radius: 4px;
            background-color: @color0;
            margin-bottom: 3px;
          }

          .note-group-name {
            font-family: "Maple Mono NF CN";
            font-size: 0.85em;
            color: @color5;
          }

          .note-group-add { color: @color2; }

          .note-action-btn {
            font-family: "Maple Mono NF CN";
            font-size: 0.8em;
            color: @color8;
            background: transparent;
            border: none;
            padding: 0px 4px;
            border-radius: 4px;
          }

          .note-action-btn:hover { color: @color1; }

          .notes-empty {
            font-family: "Maple Mono NF CN";
            font-size: 1em;
            color: @color8;
            padding: 32px;
          }

          .scratchpad-container {
            background-color: @background;
            border-radius: 12px;
            border: 1px solid @color8;
            padding: 16px;
          }

          .scratchpad-nav {
            margin-bottom: 12px;
            padding-bottom: 10px;
            border-bottom: 1px solid @color0;
          }

          .scratchpad-nav-btn {
            font-family: "Maple Mono NF CN";
            font-size: 1em;
            color: @color4;
            background: transparent;
            border: none;
            padding: 2px 10px;
            border-radius: 4px;
          }

          .scratchpad-nav-btn:hover { background-color: @color0; }
          .scratchpad-new-btn    { color: @color2; }
          .scratchpad-delete-btn { color: @color1; }

          .scratchpad-idx-label {
            font-family: "Maple Mono NF CN";
            font-size: 1em;
            font-weight: bold;
            color: @foreground;
            background-color: @color0;
            border-radius: 4px;
            padding: 2px 14px;
            border: 1px solid @color8;
            min-width: 32px;
          }

          .scratchpad-goto-input {
            font-family: "Maple Mono NF CN";
            font-size: 0.85em;
            color: @foreground;
            background-color: @color0;
            border-radius: 4px;
            padding: 2px 6px;
            border: 1px solid @color8;
            min-width: 72px;
          }

          .scratchpad-arrow-btn {
            font-family: "Maple Mono NF CN";
            font-size: 1.1em;
            color: @color4;
            background: transparent;
            border: none;
            padding: 2px 8px;
            border-radius: 4px;
          }

          .scratchpad-arrow-btn:hover {
            background-color: @color0;
            color: @foreground;
          }

          .scratchpad-content {
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
            color: @foreground;
            padding: 10px;
            background-color: @color0;
            border-radius: 6px;
            min-height: 280px;
          }

          .scratchpad-edit-btn {
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
            color: @color4;
            background-color: @color0;
            border: none;
            padding: 10px;
            border-radius: 6px;
            margin-top: 10px;
          }

          .scratchpad-edit-btn:hover {
            background-color: @color8;
            color: @foreground;
          }

          .notes-toggle-btn {
            font-family: "Material Symbols Outlined";
            font-style: normal;
            font-weight: 400;
            font-size: 1.3em;
            color: @color6;
            background: transparent;
            border: none;
            padding: .5rem .2rem .3rem .2rem;
            border-radius: 5px;
          }

          .notes-toggle-btn:hover { color: @foreground; }

          .notes-new-note-btn {
            color: @color2;
            font-size: 0.82em;
            padding: 2px 8px;
            background-color: @color0;
            border-radius: 4px;
          }
          .notes-new-note-btn:hover { color: @foreground; background-color: @color8; }

          .notes-new-group-btn {
            color: @color5;
            font-size: 0.82em;
            padding: 2px 8px;
            background-color: @color0;
            border-radius: 4px;
          }
          .notes-new-group-btn:hover { color: @foreground; background-color: @color8; }

          .scratchpad-idx-label {
            font-family: "Maple Mono NF CN";
            font-size: .8em;
            font-weight: bold;
            color: @foreground;
            background-color: @color0;
            border-radius: 4px;
            padding: 2px 14px;
            border: 1px solid @color8;
            min-width: 42px;
          }

          .scratchpad-arrow {
            font-size: 1em;
            padding: 2px 6px;
          }

          .scratchpad-close-btn { color: @color1; }
          .scratchpad-close-btn:hover { background-color: @color0; }

          .scratchpad-actions { margin-top: 10px; }

          .scratchpad-delete-btn {
            font-family: "Maple Mono NF CN";
            font-size: 0.9em;
            color: @color1;
            background-color: @color0;
            border: none;
            padding: 10px 14px;
            border-radius: 6px;
          }
          .scratchpad-delete-btn:hover {
            background-color: @color1;
            color: @background;
          }

        '';

      };
    };
}
