{ ... }:
{
  flake.modules.homeManager.eww =
    { pkgs, ... }:
    let
      pythonEnv = pkgs.python313.withPackages (
        p: with p; [
          dbus-python
          pygobject3
        ]
      );

      eww-notification-popup-listen = pkgs.writeShellScriptBin "eww-notification-popup-listen" ''
        f=/tmp/eww-notification-popup
        touch "$f"
        sleep 0.1
        cat "$f"
        ${pkgs.inotify-tools}/bin/inotifywait -q -m -e moved_to "$(dirname $f)" 2>/dev/null \
          | while IFS= read -r line; do
              echo "$line" | grep -q "$(basename $f)" && cat "$f"
            done
      '';

      eww-notification-center-listen = pkgs.writeShellScriptBin "eww-notification-center-listen" ''
        f=/tmp/eww-notification-center
        touch "$f"
        sleep 0.1
        cat "$f"
        ${pkgs.inotify-tools}/bin/inotifywait -q -m -e moved_to "$(dirname $f)" 2>/dev/null \
          | while IFS= read -r line; do
              echo "$line" | grep -q "$(basename $f)" && cat "$f"
            done
      '';

      eww-notification-dismiss-id = pkgs.writeShellScriptBin "eww-notification-dismiss-id" ''
        ${pkgs.dbus}/bin/dbus-send \
          --session \
          --type=method_call \
          --dest=org.freedesktop.Notifications \
          /org/freedesktop/Notifications \
          org.freedesktop.Notifications.CloseNotification \
          uint32:"$1"
      '';

      eww-notification-dismiss-all = pkgs.writeShellScriptBin "eww-notification-dismiss-all" ''
        ${pkgs.dbus}/bin/dbus-send \
          --session \
          --type=method_call \
          --dest=org.freedesktop.Notifications \
          /org/freedesktop/Notifications \
          org.freedesktop.Notifications.ClearAll
      '';

      eww-notif-mark-read = pkgs.writeShellScriptBin "eww-notif-mark-read" ''
        state=/tmp/eww-notif-state.json
        if [ -f "$state" ]; then
          total=$(${pkgs.jq}/bin/jq '.total // 0' "$state" 2>/dev/null || echo 0)
          printf '{"total":%d,"unread":0,"has_urgent":false}\n' "$total" \
            > "$state.tmp"
          mv "$state.tmp" "$state"
        else
          printf '{"total":0,"unread":0,"has_urgent":false}\n' > "$state"
        fi
      '';

      eww-dnd-toggle = pkgs.writeShellScriptBin "eww-dnd-toggle" ''
        dnd=/tmp/eww-dnd
        if [ -f "$dnd" ] && [ "$(cat "$dnd")" = "1" ]; then
          echo "0" > "$dnd"
        else
          echo "1" > "$dnd"
        fi
      '';

      eww-notif-icon = pkgs.writeShellScriptBin "eww-notif-icon" ''
        state=/tmp/eww-notif-state.json

        if eww active-windows 2>/dev/null | grep -q '^notification-center$'; then
          printf '\ue7f7'
          exit 0
        fi

        if [ -f /tmp/eww-dnd ] && [ "$(cat /tmp/eww-dnd)" = "1" ]; then
          printf '\ue7f6'
          exit 0
        fi

        if [ ! -f "$state" ]; then
          printf '\ue7f4'
          exit 0
        fi

        unread=$(${pkgs.jq}/bin/jq '.unread // 0'        "$state" 2>/dev/null || echo 0)
        urgent=$(${pkgs.jq}/bin/jq '.has_urgent // false' "$state" 2>/dev/null || echo false)

        if [ "$unread" -gt 0 ] && [ "$urgent" = "true" ]; then
          printf '\ue004'
        elif [ "$unread" -gt 0 ]; then
          printf '\uf4fe'
        else
          printf '\ue7f4'
        fi
      '';

      notifydScript = pkgs.writeText "eww-notifyd.py" ''
        import dbus
        import dbus.service
        from dbus.mainloop.glib import DBusGMainLoop
        import gi
        gi.require_version('GdkPixbuf', '2.0')
        gi.require_version('Gtk', '3.0')
        from gi.repository import GLib, GdkPixbuf, Gtk
        import threading
        import subprocess
        import json
        import os
        import sys

        popup_notifications  = []
        center_notifications = []

        POPUP_FILE  = '/tmp/eww-notification-popup'
        CENTER_FILE = '/tmp/eww-notification-center'
        STATE_FILE  = '/tmp/eww-notif-state.json'
        DND_FILE    = '/tmp/eww-dnd'

        unread_count      = 0
        has_urgent_unread = False


        def esc(s):
            if not s:
                return ""
            s = str(s)
            s = s.replace("'", " ")
            s = s.replace('"', " ")
            s = s.replace('\n', ' ')
            s = s.replace('\r', ' ')
            return s[:120]

        def popen(*args):
            subprocess.Popen(list(args),
                             stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL)

        def atomic_write(path, content):
            tmp = path + '.tmp'
            with open(tmp, 'w') as f:
                f.write(content + '\n')
            os.replace(tmp, path)

        def is_dnd():
            try:
                with open(DND_FILE) as f:
                    return f.read().strip() == '1'
            except Exception:
                return False

        def write_state():
            global unread_count, has_urgent_unread
            data = {
                'total':      len(center_notifications),
                'unread':     unread_count,
                'has_urgent': has_urgent_unread,
            }
            tmp = STATE_FILE + '.tmp'
            with open(tmp, 'w') as f:
                json.dump(data, f)
            os.replace(tmp, STATE_FILE)


        def lookup_desktop_name(identifier):
            """
            Given a desktop file identifier (e.g. 'com.mitchellh.ghostty' or 'kitty'),
            find its .desktop file and return the Name= field.
            """
            if not identifier:
                return None

            xdg_data = os.environ.get('XDG_DATA_DIRS', ''').split(':')
            base_dirs = xdg_data + [
                '/run/current-system/sw/share',
                os.path.expanduser('~/.nix-profile/share'),
                os.path.expanduser('~/.local/share'),
            ]

            candidates = [identifier]
            if not identifier.endswith('.desktop'):
                candidates.insert(0, identifier + '.desktop')

            for base in base_dirs:
                if not base:
                    continue
                apps_dir = os.path.join(base, 'applications')
                for candidate in candidates:
                    path = os.path.join(apps_dir, candidate)
                    if os.path.isfile(path):
                        try:
                            with open(path, encoding='utf-8', errors='replace') as f:
                                in_entry = False
                                for line in f:
                                    line = line.strip()
                                    if line == '[Desktop Entry]':
                                        in_entry = True
                                        continue
                                    if line.startswith('[') and in_entry:
                                        break
                                    if in_entry and line.startswith('Name='):
                                        return line.split('=', 1)[1].strip()
                        except Exception:
                            pass

            return None


        def resolve_app_name(app_name, app_icon, hints):
            """
            Return the most human-readable name for this notification sender.

            Priority:
              1. desktop-entry hint  → look up Name= in its .desktop file.
                 This is the standard way apps like Ghostty identify themselves —
                 they leave app_name and app_icon empty and use this hint instead.
              2. app_name if it looks like a real name (not empty, not reverse-DNS)
              3. Name= from .desktop file for app_icon
              4. Name= from .desktop file for app_name (it may be a desktop id)
              5. Last component of a reverse-DNS string, capitalised
              6. app_icon or app_name cleaned up
              7. 'Unknown'
            """
            def looks_like_rdns(s):
                return s and '.' in s and s == s.lower() and ' ' not in s

            desktop_entry = str(hints.get('desktop-entry', '''))
            if desktop_entry:
                name = lookup_desktop_name(desktop_entry)
                if name:
                    return name
                if looks_like_rdns(desktop_entry):
                    return desktop_entry.split('.')[-1].capitalize()
                return desktop_entry.capitalize()

            if app_name and not looks_like_rdns(app_name):
                return app_name

            if app_icon:
                name = lookup_desktop_name(app_icon)
                if name:
                    return name

            if app_name:
                name = lookup_desktop_name(app_name)
                if name:
                    return name

            for candidate in (app_icon, app_name):
                if candidate and '.' in candidate:
                    return candidate.split('.')[-1].capitalize()

            for candidate in (app_icon, app_name):
                if candidate:
                    return candidate.capitalize()

            return 'Unknown'


        def resolve_app_icon(icon_name):
            """
            Resolve a named icon or path to an absolute file path.

            Priority:
              1. Absolute path (with tilde expansion)
              2. file:// URI
              3. GTK icon theme lookup
              4. Manual XDG_DATA_DIRS search
            """
            if not icon_name:
                return ""

            icon_name = os.path.expanduser(icon_name)

            if icon_name.startswith('/'):
                return icon_name if os.path.isfile(icon_name) else ""

            if icon_name.startswith('file://'):
                p = os.path.expanduser(icon_name[7:])
                return p if os.path.isfile(p) else ""

            try:
                theme = Gtk.IconTheme.get_default()
                for size in (48, 32, 64, 128, 256):
                    info = theme.lookup_icon(
                        icon_name, size, Gtk.IconLookupFlags.FORCE_SIZE)
                    if info:
                        fn = info.get_filename()
                        if fn and os.path.isfile(fn):
                            return fn
            except Exception:
                pass

            xdg_data = os.environ.get('XDG_DATA_DIRS', ''').split(':')
            base_dirs = xdg_data + [
                '/run/current-system/sw/share',
                os.path.expanduser('~/.nix-profile/share'),
                os.path.expanduser('~/.local/share'),
            ]
            subdirs = [
                'icons/hicolor/48x48/apps',
                'icons/hicolor/32x32/apps',
                'icons/hicolor/64x64/apps',
                'icons/hicolor/128x128/apps',
                'icons/hicolor/256x256/apps',
                'icons/hicolor/scalable/apps',
                'icons/Papirus/48x48/apps',
                'icons/Papirus-Dark/48x48/apps',
                'pixmaps',
            ]
            for base in base_dirs:
                if not base:
                    continue
                for sub in subdirs:
                    for ext in ('.png', '.svg', '.xpm'):
                        p = os.path.join(base, sub, icon_name + ext)
                        if os.path.isfile(p):
                            return p

            return ""


        def extract_image_from_hints(hints, notif_id):
            """
            Extract a notification image from DBus hints and return a path to a PNG.

            The freedesktop spec defines three ways an app can send an image:

              1. image-path hint — either:
                   a. An absolute file path or file:// URI  → use directly
                   b. A named icon (e.g. 'com.mitchellh.ghostty') → resolve via
                      GTK icon theme / directory search.
                      This is what Ghostty actually sends.

              2. image-data hint — raw ARGB pixel struct (iiibiiay).
                      Uses GLib.Bytes.new() to prevent Python GC from freeing
                      the buffer while GdkPixbuf is still writing the PNG.

              3. icon_data hint — deprecated alias for image-data.
            """
            for key in ('image-path', 'image_path'):
                if key in hints:
                    value = os.path.expanduser(str(hints[key]))

                    if value.startswith('file://'):
                        value = value[7:]

                    if value.startswith('/') and os.path.isfile(value):
                        return value
                    else:
                        resolved = resolve_app_icon(value)
                        if resolved:
                            return resolved

            for key in ('image-data', 'image_data', 'icon_data'):
                if key in hints:
                    try:
                        d         = hints[key]
                        width     = int(d[0])
                        height    = int(d[1])
                        rowstride = int(d[2])
                        has_alpha = bool(d[3])
                        bps       = int(d[4])
                        raw       = bytes(d[6])

                        gbytes = GLib.Bytes.new(raw)
                        pixbuf = GdkPixbuf.Pixbuf.new_from_bytes(
                            gbytes,
                            GdkPixbuf.Colorspace.RGB,
                            has_alpha,
                            bps,
                            width,
                            height,
                            rowstride,
                        )
                        out = f'/tmp/eww-notif-img-{notif_id}.png'
                        pixbuf.savev(out, 'png', [], [])
                        return out
                    except Exception as e:
                        print(f'[eww-notifyd] image-data decode failed: {e}',
                              file=sys.stderr)

            return None


        def render_popup_item(item):
            if item.urgency == 0:   uclass = "notification-popup-low"
            elif item.urgency == 2: uclass = "notification-popup-critical"
            else:                   uclass = "notification-popup-normal"

            icon_w = (
                "(image :image-width 48 :image-height 48 :path '" + item.icon_path + "')"
                if item.icon_path else ""
            )

            return (
                "(box :class 'notification-popup-item " + uclass + "'"
                " :orientation 'v' :space-evenly false :spacing 4"
                " (box :orientation 'h' :space-evenly false :spacing 8"
                " " + icon_w +
                " (box :orientation 'v' :space-evenly false :spacing 2 :hexpand true"
                "   (box :orientation 'h' :space-evenly false"
                "     (label :class 'notification-popup-app'"
                "            :text '" + esc(item.app_name) + "'"
                "            :halign 'start' :hexpand true)"
                "     (button :class 'notification-popup-dismiss'"
                "             :onclick 'eww close notification-popup' 'x'))"
                "   (label :class 'notification-popup-summary'"
                "          :text '" + esc(item.summary) + "'"
                "          :halign 'start' :wrap true :limit-width 36)"
                "   (label :class 'notification-popup-body'"
                "          :text '" + esc(item.body) + "'"
                "          :halign 'start' :wrap true :limit-width 36))))"
            )


        def render_center_item(item):
            if item.urgency == 0:   uclass = "notification-low"
            elif item.urgency == 2: uclass = "notification-critical"
            else:                   uclass = "notification-normal"

            icon_w = (
                "(image :image-width 32 :image-height 32 :path '" + item.icon_path + "')"
                if item.icon_path else ""
            )

            return (
                "(box :class 'notification-item " + uclass + "'"
                " :orientation 'h' :space-evenly false :spacing 8"
                " " + icon_w +
                " (box :orientation 'v' :space-evenly false :spacing 3 :hexpand true"
                "   (box :orientation 'h' :space-evenly false :spacing 4"
                "     (label :class 'notification-app'"
                "            :text '" + esc(item.app_name) + "'"
                "            :halign 'start' :hexpand true)"
                "     (button :class 'notification-dismiss-btn'"
                "             :onclick 'eww-notification-dismiss-id "
                + str(item.notif_id) + "' 'x'))"
                "   (label :class 'notification-summary'"
                "          :text '" + esc(item.summary) + "'"
                "          :halign 'start' :wrap true :limit-width 40)"
                "   (label :class 'notification-body'"
                "          :text '" + esc(item.body) + "'"
                "          :halign 'start' :wrap true :limit-width 40)))"
            )


        def write_popup():
            if not popup_notifications:
                content = "(box)"
            else:
                items = " ".join(render_popup_item(n) for n in popup_notifications)
                content = "(box :orientation 'v' :space-evenly false :spacing 6 " + items + ")"
            atomic_write(POPUP_FILE, content)


        def write_center():
            if not center_notifications:
                content = (
                    "(label :class 'notification-empty'"
                    " :text 'No notifications'"
                    " :halign 'center' :valign 'center')"
                )
            else:
                items = " ".join(render_center_item(n) for n in center_notifications)
                content = (
                    "(box :orientation 'v' :space-evenly false"
                    " :class 'notification-list' :spacing 6 " + items + ")"
                )
            atomic_write(CENTER_FILE, content)


        def expire_popup(notif):
            if notif in popup_notifications:
                popup_notifications.remove(notif)
            write_popup()
            if not popup_notifications:
                popen('eww', 'close', 'notification-popup')


        class Notification:
            _counter = 1

            def __init__(self, app_name, summary, body, icon_path, urgency, notif_id):
                self.app_name  = app_name
                self.summary   = summary   or ""
                self.body      = body      or ""
                self.icon_path = icon_path or ""
                self.urgency   = urgency
                self.notif_id  = notif_id


        class NotificationServer(dbus.service.Object):
            def __init__(self):
                bus_name = dbus.service.BusName(
                    'org.freedesktop.Notifications',
                    bus=dbus.SessionBus())
                dbus.service.Object.__init__(
                    self, bus_name, '/org/freedesktop/Notifications')

            @dbus.service.method(
                'org.freedesktop.Notifications',
                in_signature='susssasa{sv}i',
                out_signature='u')
            def Notify(self, app_name, replaces_id, app_icon,
                       summary, body, actions, hints, timeout):
                global popup_notifications, center_notifications
                global unread_count, has_urgent_unread

                urgency = 1
                if 'urgency' in hints:
                    try:
                        urgency = int(hints['urgency'])
                    except Exception:
                        pass

                rid = int(replaces_id)
                if rid != 0:
                    nid = rid
                    old = next(
                        (n for n in center_notifications if n.notif_id == rid), None)
                    if old and old.icon_path.startswith('/tmp/eww-notif-img-'):
                        try:
                            os.unlink(old.icon_path)
                        except Exception:
                            pass
                    popup_notifications  = [n for n in popup_notifications  if n.notif_id != rid]
                    center_notifications = [n for n in center_notifications if n.notif_id != rid]
                else:
                    nid = Notification._counter
                    Notification._counter += 1

                resolved_name = resolve_app_name(str(app_name), str(app_icon), hints)

                icon_path = extract_image_from_hints(hints, nid)
                if not icon_path:
                    icon_path = resolve_app_icon(str(app_icon))

                notif = Notification(resolved_name, summary, body, icon_path, urgency, nid)

                popup_notifications.insert(0, notif)
                center_notifications.insert(0, notif)
                if len(center_notifications) > 50:
                    evicted = center_notifications.pop()
                    if evicted.icon_path.startswith('/tmp/eww-notif-img-'):
                        try:
                            os.unlink(evicted.icon_path)
                        except Exception:
                            pass

                unread_count += 1
                if urgency == 2:
                    has_urgent_unread = True

                write_popup()
                write_center()
                write_state()

                if not is_dnd():
                    popen('eww', 'open', 'notification-popup')
                    t = threading.Timer(7.0, expire_popup, args=[notif])
                    t.daemon = True
                    t.start()

                return dbus.UInt32(nid)

            @dbus.service.method('org.freedesktop.Notifications', in_signature='u')
            def CloseNotification(self, nid):
                global popup_notifications, center_notifications
                nid = int(nid)

                target = next(
                    (n for n in center_notifications if n.notif_id == nid), None)
                if target and target.icon_path.startswith('/tmp/eww-notif-img-'):
                    try:
                        os.unlink(target.icon_path)
                    except Exception:
                        pass

                popup_notifications  = [n for n in popup_notifications  if n.notif_id != nid]
                center_notifications = [n for n in center_notifications if n.notif_id != nid]

                write_popup()
                write_center()
                write_state()

                if not popup_notifications:
                    popen('eww', 'close', 'notification-popup')

                self.NotificationClosed(dbus.UInt32(nid), dbus.UInt32(3))

            @dbus.service.method('org.freedesktop.Notifications')
            def ClearAll(self):
                global popup_notifications, center_notifications
                global unread_count, has_urgent_unread

                for notif in center_notifications:
                    if notif.icon_path.startswith('/tmp/eww-notif-img-'):
                        try:
                            os.unlink(notif.icon_path)
                        except Exception:
                            pass

                popup_notifications  = []
                center_notifications = []
                unread_count         = 0
                has_urgent_unread    = False

                write_popup()
                write_center()
                write_state()
                popen('eww', 'close', 'notification-popup')

            @dbus.service.method(
                'org.freedesktop.Notifications', out_signature='as')
            def GetCapabilities(self):
                return ['body', 'persistence', 'icon-static']

            @dbus.service.method(
                'org.freedesktop.Notifications', out_signature='ssss')
            def GetServerInformation(self):
                return ('eww-notifyd', 'custom', '1.0', '1.2')

            @dbus.service.signal('org.freedesktop.Notifications', signature='uu')
            def NotificationClosed(self, nid, reason):
                pass

            @dbus.service.signal('org.freedesktop.Notifications', signature='us')
            def ActionInvoked(self, nid, action_key):
                pass


        DBusGMainLoop(set_as_default=True)
        write_popup()
        write_center()
        write_state()
        server = NotificationServer()
        GLib.MainLoop().run()
      '';

      eww-notifyd = pkgs.stdenv.mkDerivation {
        name = "eww-notifyd";

        nativeBuildInputs = with pkgs; [
          wrapGAppsHook3
          gobject-introspection
        ];

        buildInputs = with pkgs; [
          glib
          gdk-pixbuf
          pango
          atk
          gtk3
          pythonEnv
        ];

        dontUnpack = true;

        installPhase = ''
          mkdir -p $out/bin $out/libexec
          cp ${notifydScript} $out/libexec/eww-notifyd.py
          cat > $out/bin/eww-notifyd << EOF
          #!${pkgs.bash}/bin/bash
          exec ${pythonEnv}/bin/python3 $out/libexec/eww-notifyd.py "\$@"
          EOF
          chmod +x $out/bin/eww-notifyd
        '';
      };
    in
    {
      home.packages = with pkgs; [
        inotify-tools
        dbus
        libnotify
        jq
        gdk-pixbuf
        atk
        gtk3
        eww-notifyd
        eww-notification-popup-listen
        eww-notification-center-listen
        eww-notification-dismiss-id
        eww-notification-dismiss-all
        eww-notif-mark-read
        eww-dnd-toggle
        eww-notif-icon
      ];

      systemd.user.services.eww-notifyd = {
        Unit = {
          Description = "eww notification daemon";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          Type = "simple";
          ExecStart = "${eww-notifyd}/bin/eww-notifyd";
          Restart = "on-failure";
          RestartSec = "2s";
        };
        Install = {
          WantedBy = [ "graphical-session.target" ];
        };
      };
    };
}
