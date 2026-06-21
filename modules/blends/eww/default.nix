_:
let
  mkEwwCtl =
    { pkgs }:
    let
      quotes-json = pkgs.writeText "eww-quotes.json" (builtins.readFile ./assets/quotes.json);

      python-script = pkgs.writeText "python-script.py" /* python */ ''
        #!/usr/bin/env python3

        import argparse
        import json
        import os
        import re
        import subprocess
        import sys
        import time
        from pathlib import Path

        HOME     = Path.home()
        CACHE    = HOME / ".cache"
        CONFIG   = HOME / ".config" / "eww"
        ASSETS   = CONFIG / "assets"
        TMP      = Path("/tmp")

        USERNAME    = os.environ.get("USER", "")
        QUOTES_FILE = Path(os.environ.get("EWW_QUOTES_FILE", str(ASSETS / "quotes.json")))

        def run(cmd: list, default: str = "") -> str:
            try:
                return subprocess.check_output(
                    cmd, text=True, stderr=subprocess.DEVNULL
                ).strip()
            except Exception:
                return default

        def popen(*cmd):
            subprocess.Popen(list(cmd), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        def atomic_write(path: Path, content: str):
            tmp = Path(str(path) + ".tmp")
            tmp.write_text(content + "\n")
            tmp.rename(path)

        INOTIFYWAIT = os.environ.get("INOTIFYWAIT", "inotifywait")

        def inotify_watch(path: Path, events: str = "close_write"):
            watch_target = str(path.parent) if events == "moved_to" else str(path)
            proc = subprocess.Popen(
                [INOTIFYWAIT, "-q", "-m", "-e", events, watch_target],
                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
            )
            for line in proc.stdout:
                if events == "moved_to":
                    if path.name.encode() in line:
                        yield
                else:
                    yield

        def vpn_connected() -> bool:
            out = run(["mullvad", "status"])
            if out:
                return out.startswith("Connected")
            return bool(re.search(r"(tun|wg|vpn)\d+.*UP", run(["ip", "link", "show"])))

        def vpn_label() -> str:
            out = run(["mullvad", "status"])
            if out and out.startswith("Connected"):
                for line in out.splitlines():
                    if "Visible location" in line:
                        return re.sub(r"\. IPv4.*", "", line.split(":", 1)[-1].strip())
            m = re.search(r"(tun|wg|vpn)\d+", run(["ip", "link", "show"]))
            return m.group(0) if m else ""

        def get_active_player() -> str:
            players = run(["playerctl", "-l"]).splitlines()
            if not players:
                return ""
            for p in players:
                if "spotify" in p.lower():
                    return p
            for p in players:
                if "mpd" in p.lower():
                    return "mpd"
            return players[0]

        def playerctl(*args, player: str = "") -> str:
            if not player:
                player = get_active_player()
            if not player:
                return ""
            return run(["playerctl", f"--player={player}"] + list(args))

        def brightnessctl_pct() -> int:
            out = run(["brightnessctl", "-m"])
            m = re.search(r",(\d+)%", out)
            return int(m.group(1)) if m else 0

        BAT = Path("/sys/class/power_supply/BAT0")

        def battery_percent() -> str:
            return (BAT / "capacity").read_text().strip()

        def battery_icon() -> str:
            per    = int(battery_percent())
            status = (BAT / "status").read_text().strip()
            if status == "Charging":
                if   per > 90: return "\ue1a3"
                elif per > 80: return "\uf0a7"
                elif per > 60: return "\uf0a6"
                elif per > 50: return "\uf0a5"
                elif per > 30: return "\uf0a4"
                elif per > 20: return "\uf0a3"
                else:          return "\uf0a2"
            else:
                if   per > 90: return "\ue1a4"
                elif per > 80: return "\uebd2"
                elif per > 70: return "\uebd4"
                elif per > 60: return "\uebe2"
                elif per > 40: return "\uebdd"
                elif per > 20: return "\uebe0"
                elif per > 10: return "\uebd9"
                elif per > 0:  return "\ue19c"
                else:          return "\ue1a6"

        def cmd_battery(args):
            if   args.action == "icon":    print(battery_icon())
            elif args.action == "percent": print(battery_percent())

        def brightness_icon() -> str:
            pct = brightnessctl_pct()
            if   pct <= 15: return "\uf7e8"
            elif pct <= 60: return "\ue1ae"
            else:           return "\ue3ac"

        def cmd_brightness(args):
            if args.action == "icon": print(brightness_icon())

        def sunsetr_running() -> bool:
            return bool(run(["pgrep", "-x", "sunsetr"]))

        def cmd_sunsetr(args):
            if args.action == "toggle":
                if sunsetr_running():
                    popen("sunsetr", "stop")
                else:
                    popen("sunsetr", "restart")

        def volume_pct() -> int:
            raw = run(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
            m = re.search(r"(\d+\.\d+)", raw)
            return int(float(m.group(1)) * 100) if m else 0

        def volume_muted() -> bool:
            return "MUTED" in run(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])

        def volume_icon() -> str:
            vol = volume_pct()
            if volume_muted() or vol == 0: return "\ue04f"
            elif vol <= 40:                return "\ue04d"
            else:                          return "\ue050"

        def cmd_volume(args):
            if args.action == "icon": print(volume_icon())

        def wifi_state() -> str:
            for p in Path("/sys/class/net").glob("w*/operstate"):
                return p.read_text().strip()
            return "down"

        def wifi_icon() -> str:
            if wifi_state() == "down": return "\ue1da"
            return "\ue1d8" if vpn_connected() else "\uf067"

        def wifi_name() -> str:
            out  = run(["nmcli", "-t", "-f", "active,ssid", "dev", "wifi"])
            ssid = next((l[4:] for l in out.splitlines() if l.startswith("yes:")), "")
            result = f"Connected to {ssid}" if ssid else ""
            if vpn_connected():
                loc = vpn_label()
                if loc:
                    result += f" ({loc})"
            return result

        def cmd_wifi(args):
            if   args.action == "icon": print(wifi_icon())
            elif args.action == "name": print(wifi_name())

        def cmd_vpn(args):
            if args.action == "toggle":
                if vpn_connected(): popen("mullvad", "disconnect")
                else:               popen("mullvad", "connect")

        def cmd_calendar(args):
            print(int(run(["date", "+%m"])) - 1)

        _COLORS_TEMPLATE = """\
        /* Pywal colors for eww — generated by eww-ctl colors generate */
        @define-color background {background};
        @define-color foreground {foreground};
        @define-color cursor     {cursor};
        @define-color color0     {color0};
        @define-color color1     {color1};
        @define-color color2     {color2};
        @define-color color3     {color3};
        @define-color color4     {color4};
        @define-color color5     {color5};
        @define-color color6     {color6};
        @define-color color7     {color7};
        @define-color color8     {color8};
        @define-color color9     {color9};
        @define-color color10    {color10};
        @define-color color11    {color11};
        @define-color color12    {color12};
        @define-color color13    {color13};
        @define-color color14    {color14};
        @define-color color15    {color15};
        """

        def cmd_colors(args):
            if args.action == "generate":
                wal_sh = CACHE / "wal" / "colors.sh"
                if not wal_sh.exists():
                    print("ERROR: ~/.cache/wal/colors.sh not found", file=sys.stderr)
                    sys.exit(1)
                colors = {}
                for line in wal_sh.read_text().splitlines():
                    m = re.match(r"^(\w+)='(#[0-9a-fA-F]+)'", line)
                    if m:
                        colors[m.group(1)] = m.group(2)
                CONFIG.mkdir(parents=True, exist_ok=True)
                (CONFIG / "colors.css").write_text(_COLORS_TEMPLATE.format(**colors))

        def workspace_literal() -> str:
            try:
                workspaces = sorted(
                    json.loads(run(["niri", "msg", "--json", "workspaces"])),
                    key=lambda w: w["idx"],
                )
                windows    = json.loads(run(["niri", "msg", "--json", "windows"]))
            except (json.JSONDecodeError, Exception):
                return "(box)"

            occupied_ids = {w["workspace_id"] for w in windows}
            buttons = []
            for ws in workspaces:
                wid     = ws["id"]
                idx     = ws["idx"]
                focused = ws["is_focused"]
                if focused:               cls = "focused"
                elif wid in occupied_ids: cls = "occupied"
                else:                     cls = "empty"
                buttons.append(
                    f'(button :onclick "niri msg action focus-workspace {idx}" '
                    f':class "ws-btn" (box :class "{cls}"))'
                )

            inner = " ".join(buttons)
            return (
                f'(box :class "works" :orientation "v" :halign "center" '
                f':valign "start" :space-evenly "false" :spacing "6" {inner})'
            )


        def cmd_workspace(args):
            print(workspace_literal(), flush=True)
            proc = subprocess.Popen(
                ["niri", "msg", "event-stream"],
                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
            )
            for line in proc.stdout:
                if any(e in line for e in (
                    "WorkspacesChanged", "Workspace focused",
                    "WindowOpenedOrChanged", "WindowClosed",
                )):
                    print(workspace_literal(), flush=True)

        _MUSIC_DIR      = HOME / "Music"
        _FALLBACK_COVER = ASSETS / "fallback.png"

        def music_cover(player: str) -> str:
            if "mpd" in player.lower():
                current = run(["mpc", "current", "-f", "%file%"])
                src = _MUSIC_DIR / current
                out = TMP / "cover.png"
                try:
                    subprocess.run(
                        ["ffmpeg", "-i", str(src), str(out), "-y"],
                        capture_output=True, check=True,
                    )
                    return str(out)
                except Exception:
                    return str(_FALLBACK_COVER)

            art_url  = playerctl("metadata", "mpris:artUrl",  player=player)
            track_id = playerctl("metadata", "mpris:trackid", player=player)
            page_url = playerctl("metadata", "xesam:url",     player=player)

            yt_id = None
            if page_url:
                m = re.search(r"(?:v=|youtu\.be/)([^&?/]+)", page_url)
                if m:
                    yt_id = m.group(1)

            if yt_id:
                track_id = yt_id
                if not art_url:
                    art_url = f"https://img.youtube.com/vi/{yt_id}/maxresdefault.jpg"

            track_id = re.sub(r"[^a-zA-Z0-9_-]", "", track_id)[-16:] or "default"
            cover    = TMP / f"cover-{track_id}.png"

            if art_url and not (cover.exists() and cover.stat().st_size > 0):
                try:
                    subprocess.run(
                        ["curl", "-s", "-L", "-A", "Mozilla/5.0", art_url, "-o", str(cover)],
                        capture_output=True, timeout=10,
                    )
                except Exception:
                    pass
                if yt_id:
                    try:
                        subprocess.run(
                            ["convert", str(cover), "-gravity", "Center",
                             "-extent", "720x720", str(cover)],
                            capture_output=True, check=True,
                        )
                    except Exception:
                        pass

            if cover.exists() and cover.stat().st_size > 0:
                return str(cover)

            fallback = TMP / "cover-default.png"
            if not fallback.exists():
                import shutil
                shutil.copy2(str(_FALLBACK_COVER), str(fallback))
            return str(fallback)

        def music_percent(player: str) -> str:
            pos    = playerctl("position", player=player)
            length = playerctl("metadata", "mpris:length", player=player)
            try:
                pct = (float(pos) / (float(length) / 1_000_000)) * 100
                return str(max(0, min(100, int(pct))))
            except (ValueError, ZeroDivisionError):
                return "0"


        _MUSIC_DEFAULTS = {
            "title": "Nothing Playing", "artist": "Offline", "album": "Album",
            "status": "Stopped", "statusicon": "", "player": "none",
            "coverloc": str(_FALLBACK_COVER), "time": "0:00", "length": "0:00",
            "percent": "0", "duration": "0",
        }

        def cmd_music(args):
            player = get_active_player()
            action = args.action

            if not player:
                print(_MUSIC_DEFAULTS.get(action, ""))
                return

            if   action == "next":       popen("playerctl", f"--player={player}", "next")
            elif action == "previous":   popen("playerctl", f"--player={player}", "previous")
            elif action == "toggle":     popen("playerctl", f"--player={player}", "play-pause")
            elif action == "title":      print(playerctl("metadata", "--format", "{{title}}",            player=player) or "Nothing Playing")
            elif action == "artist":     print(playerctl("metadata", "--format", "{{artist}}",           player=player) or "Offline")
            elif action == "album":      print(playerctl("metadata", "--format", "{{album}}",            player=player) or "Album")
            elif action == "status":     print(playerctl("status",                                       player=player) or "Stopped")
            elif action == "time":       print(playerctl("position", "--format", "{{ duration(position) }}", player=player) or "0:00")
            elif action == "length":     print(playerctl("metadata", "--format", "{{ duration(mpris:length) }}", player=player) or "0:00")
            elif action == "player":     print(player)
            elif action == "coverloc":   print(music_cover(player))
            elif action in ("percent", "duration"): print(music_percent(player))
            elif action == "statusicon":
                s = playerctl("status", player=player)
                print("" if s == "Playing" else "" if s == "Paused" else "")

        def cmd_pfp(args):
            for ext in ("png", "jpg", "jpeg", "webp"):
                p = ASSETS / f"{USERNAME}-profile.{ext}"
                if p.exists():
                    print(p)
                    return
            print(ASSETS / "fallback-profile.png")

        _CACHE_QUOTE  = TMP / "eww-quote.txt"
        _CACHE_AUTHOR = TMP / "eww-author.txt"

        def quotes_pick():
            import random
            quotes = json.loads(QUOTES_FILE.read_text())
            while True:
                q = random.choice(quotes)
                if q.get("text"):
                    _CACHE_QUOTE.write_text(q["text"])
                    _CACHE_AUTHOR.write_text(q.get("author", "Unknown"))
                    return q["text"], q.get("author", "Unknown")


        def cmd_quotes(args):
            if not _CACHE_QUOTE.exists() or _CACHE_QUOTE.stat().st_size == 0:
                quotes_pick()

            if args.action == "quote":
                text, author = quotes_pick()
                popen("eww", "update", f"quote_author={author}")
                print(text)
            elif args.action == "author":
                if not _CACHE_AUTHOR.exists():
                    quotes_pick()
                print(_CACHE_AUTHOR.read_text())
            elif args.action == "update":
                quotes_pick()

        def _read_meminfo() -> dict:
            info = {}
            with open("/proc/meminfo") as f:
                for line in f:
                    k, _, v = line.partition(":")
                    info[k.strip()] = int(v.strip().split()[0])
            return info


        def cmd_sysinfo(args):
            if args.action == "mem":
                info  = _read_meminfo()
                total = info["MemTotal"]
                used  = total
                for k in ("MemFree", "Buffers", "Cached", "SReclaimable"):
                    used -= info.get(k, 0)
                print(int((used / total) * 100))

            elif args.action == "cpu":
                def _stats():
                    fields = list(map(int, open("/proc/stat").readline().split()[1:]))
                    return sum(fields), fields[3]  # total, idle

                t1, i1 = _stats()
                time.sleep(0.15)
                t2, i2 = _stats()
                dt, di = t2 - t1, i2 - i1
                print(int((1 - di / dt) * 100) if dt else 0)


        _DISK_SKIP_FSTYPES = {
            "tmpfs", "devtmpfs", "efivarfs", "overlay", "proc", "sysfs",
            "cgroup", "cgroup2", "devpts", "none", "squashfs", "autofs",
            "binfmt_misc", "mqueue", "pstore", "bpf", "tracefs",
            "configfs", "debugfs", "fusectl", "hugetlbfs", "ramfs",
        }

        def _human_bytes(b: float) -> str:
            for unit in ("B", "K", "M", "G", "T"):
                if b < 1024:
                    return f"{b:.0f}{unit}" if unit == "B" else f"{b:.1f}{unit}"
                b /= 1024
            return f"{b:.1f}P"

        def _disk_usage_total() -> str:
            out = run(["df", "-B1", "--output=source,fstype,size,used"])
            seen = set()
            total_size = total_used = 0
            for line in out.splitlines()[1:]:
                parts = line.split()
                if len(parts) != 4:
                    continue
                source, fstype, size, used = parts
                if fstype in _DISK_SKIP_FSTYPES:
                    continue
                if not source.startswith("/dev"):
                    continue
                if source in seen:
                    continue
                seen.add(source)
                total_size += int(size)
                total_used += int(used)
            return f"{_human_bytes(total_used)} / {_human_bytes(total_size - total_used)}"


        def cmd_task(args):
            if args.action == "up":
                out = run(["uptime", "-p"])
                out = (out.replace("up ", "")
                          .replace(" day,", "d").replace(" days,", "d")
                          .replace(" hours,", "h").replace(" minutes", "m"))
                print(out or "less than a minute")

            elif args.action == "cpuavg":
                parts = open("/proc/stat").readline().split()
                user, nice, sys_t, idle = int(parts[1]), int(parts[2]), int(parts[3]), int(parts[4])
                total = user + nice + sys_t + idle
                print(f"{int((user + sys_t) * 100 / total)}%" if total else "0%")

            elif args.action == "disk":
                print(_disk_usage_total())

            elif args.action == "mem":
                info  = _read_meminfo()
                total = info["MemTotal"]
                used  = total
                for k in ("MemFree", "Buffers", "Cached", "SReclaimable"):
                    used -= info.get(k, 0)
                print(f"{used // 1024 // 1024}G / {total // 1024 // 1024}G")

            elif args.action == "swap":
                info  = _read_meminfo()
                total = info.get("SwapTotal", 0)
                used  = total - info.get("SwapFree", 0)
                print(f"{used // 1024 // 1024}G / {total // 1024 // 1024}G")

        _ANSI = re.compile(r"\x1b\[[0-9;]*[JKmsu]")

        def _todo_items() -> list:
            raw   = run(["todo.sh", "list"])
            lines = raw.splitlines()[:-2]
            lines = [_ANSI.sub("", l) for l in lines]
            return [l for l in lines if not re.match(r"\d+\s+x", l)]

        def _clean(lines: list) -> list:
            return [re.sub(r"^\d+\s+\([A-Z]\)\s+", "", l) for l in lines]

        def cmd_todo(args):
            items    = _todo_items()
            apri     = [l for l in items if re.match(r"^\d+\s+\(A\)", l)]
            otherpri = [l for l in items if not re.match(r"^\d+\s+\(A\)", l)]
            action   = args.action

            if   action == "apri":          print("\n".join(_clean(apri)))
            elif action == "aprinum":        print(len(apri))
            elif action == "otherpri":       print("\n".join(_clean(otherpri)))
            elif action == "otherprinum":    print(len(otherpri))
            elif action == "totnum":         print(len(items))
            elif action == "adaptive":
                src = apri if apri else otherpri
                print("\n".join(_clean(src)))
            elif action == "adaptivenum":
                print(len(apri) if apri else len(otherpri))
            elif action == "appoint":
                out  = run(["calcurse", "-n"])
                line = next((l for l in out.splitlines()[1:] if l.strip()), "...")
                m    = re.search(r"\] (.+)$", line)
                print(m.group(1) if m else line.strip())
            elif action == "appoint-time":
                out  = run(["calcurse", "-n"])
                line = next((l for l in out.splitlines()[1:] if l.strip()), "...")
                m    = re.search(r"\[(.+)\]", line)
                if m:
                    t = re.sub(r"(\d+):0?(\d+)", r"\1h \2min", m.group(1))
                    print(t)


        _WEATHER_CACHE = CACHE / "eww" / "weather"
        _WEATHER_TTL   = 1800

        _WEATHER_ICONS = {
            "50d": ("", "#7AA2F7"), "50n": ("", "#7AA2F7"),
            "01d": ("", "#E0AF68"), "01n": ("", "#BB9AF7"),
            "02d": ("", "#A9B1D6"), "02n": ("", "#A9B1D6"),
            "03d": ("", "#A9B1D6"), "03n": ("", "#A9B1D6"),
            "04d": ("", "#A9B1D6"), "04n": ("", "#A9B1D6"),
            "09d": ("", "#7AA2F7"), "09n": ("", "#7AA2F7"),
            "10d": ("", "#7AA2F7"), "10n": ("", "#7AA2F7"),
            "11d": ("", "#E0AF68"), "11n": ("", "#E0AF68"),
            "13d": ("", "#C0CAF5"), "13n": ("", "#C0CAF5"),
            "40d": ("", "#7DCFFF"), "40n": ("", "#7DCFFF"),
        }

        def _weather_stale(key: str) -> bool:
            f = _WEATHER_CACHE / key
            if not f.exists():
                return True
            return (time.time() - f.stat().st_mtime) > _WEATHER_TTL

        def _weather_fetch():
            _WEATHER_CACHE.mkdir(parents=True, exist_ok=True)
            secret = Path("/run/agenix/weather")
            api_key = city = ""
            if secret.exists():
                for line in secret.read_text().splitlines():
                    if   line.startswith("WEATHER_API_KEY="): api_key = line.split("=", 1)[1].strip().strip('"').strip("'")
                    elif line.startswith("WEATHER_CITY="):    city    = line.split("=", 1)[1].strip().strip('"').strip("'")

            if not api_key or not city:
                return

            try:
                import urllib.request
                url = (f"http://api.openweathermap.org/data/2.5/weather"
                       f"?APPID={api_key}&q={city}&units=metric")
                with urllib.request.urlopen(url, timeout=10) as r:
                    data = json.loads(r.read())

                icon_code   = data["weather"][0]["icon"]
                icon, color = _WEATHER_ICONS.get(icon_code, ("", "#A9B1D6"))

                (_WEATHER_CACHE / "weather-stat").write_text(data["weather"][0]["description"].title())
                (_WEATHER_CACHE / "weather-degree").write_text(f"{int(data['main']['temp'])}°C")
                (_WEATHER_CACHE / "weather-hex").write_text(color)
                (_WEATHER_CACHE / "weather-icon").write_text(icon)
                (_WEATHER_CACHE / "weather-city").write_text(data["name"])
                (_WEATHER_CACHE / "weather-country").write_text(data["sys"]["country"])
            except Exception as e:
                print(f"[eww-ctl weather] fetch failed: {e}", file=sys.stderr)

        def _weather_get(key: str, default: str) -> str:
            if _weather_stale(key):
                _weather_fetch()
            f = _WEATHER_CACHE / key
            return f.read_text().strip() if f.exists() else default

        def cmd_weather(args):
            if   args.action == "getdata": _weather_fetch()
            elif args.action == "icon":    print(_weather_get("weather-icon",    "󰖐"))
            elif args.action == "city":    print(_weather_get("weather-city",    "South Orange"))
            elif args.action == "country": print(_weather_get("weather-country", "US"))
            elif args.action == "temp":    print(_weather_get("weather-degree",  "--°F"))
            elif args.action == "hex":     print(_weather_get("weather-hex",     "#A9B1D6"))
            elif args.action == "stat":    print(_weather_get("weather-stat",    "Unavailable"))

        _N_POPUP  = TMP / "eww-notification-popup"
        _N_CENTER = TMP / "eww-notification-center"
        _N_STATE  = TMP / "eww-notif-state.json"
        _N_DND    = TMP / "eww-dnd"

        def cmd_notif(args):
            action = args.action

            if action == "popup-listen":
                _N_POPUP.touch()
                time.sleep(0.1)
                content = _N_POPUP.read_text().strip()
                if content:
                    print(content, flush=True)
                for _ in inotify_watch(_N_POPUP, "moved_to"):
                    content = _N_POPUP.read_text().strip()
                    if content:
                        print(content, flush=True)

            elif action == "center-listen":
                _N_CENTER.touch()
                time.sleep(0.1)
                content = _N_CENTER.read_text().strip()
                if content:
                    print(content, flush=True)
                for _ in inotify_watch(_N_CENTER, "moved_to"):
                    content = _N_CENTER.read_text().strip()
                    if content:
                        print(content, flush=True)

            elif action == "dismiss":
                run(["dbus-send", "--session", "--type=method_call",
                     "--dest=org.freedesktop.Notifications",
                     "/org/freedesktop/Notifications",
                     "org.freedesktop.Notifications.CloseNotification",
                     f"uint32:{args.id}"])

            elif action == "dismiss-all":
                run(["dbus-send", "--session", "--type=method_call",
                     "--dest=org.freedesktop.Notifications",
                     "/org/freedesktop/Notifications",
                     "org.freedesktop.Notifications.ClearAll"])

            elif action == "mark-read":
                if _N_STATE.exists():
                    state = json.loads(_N_STATE.read_text())
                else:
                    state = {"total": 0}
                state["unread"]     = 0
                state["has_urgent"] = False
                atomic_write(_N_STATE, json.dumps(state))

            elif action == "dnd-toggle":
                current = _N_DND.read_text().strip() if _N_DND.exists() else "0"
                _N_DND.write_text("0" if current == "1" else "1")

            elif action == "icon":
                if "notification-center" in run(["eww", "active-windows"]):
                    print("\ue7f7"); return
                if _N_DND.exists() and _N_DND.read_text().strip() == "1":
                    print("\ue7f6"); return
                if not _N_STATE.exists():
                    print("\ue7f4"); return
                state  = json.loads(_N_STATE.read_text())
                unread = state.get("unread", 0)
                urgent = state.get("has_urgent", False)
                if unread > 0 and urgent: print("\ue004")
                elif unread > 0:          print("\uf4fe")
                else:                     print("\ue7f4")

        def _eww_open(w: str) -> bool:
            return w in run(["eww", "active-windows"])

        def cmd_popup(args):
            window = args.window

            if window == "wifi":
                popen("nm-connection-editor"); return

            if window == "audio":
                popen("pwvucontrol"); return

            if window == "notification-center":
                if _eww_open("notification-center"):
                    popen("eww", "close", "notification-center")
                else:
                    cmd_notif(type("A", (), {"action": "mark-read"})())
                    popen("eww", "open", "notification-center")
                return

            if _eww_open(window): popen("eww", "close", window)
            else:                 popen("eww", "open",  window)

        def cmd_open(args):
            popen("eww", "close", "dashboard")
            app = args.app
            if   app == "zen-browser": popen("zen-beta")
            elif app == "github":      popen("xdg-open", "https://github.com")
            elif app == "codeberg":    popen("xdg-open", "https://codeberg.org")
            elif app == "nvim":        popen("kitty", "-e", "nvim")
            elif app == "terminal":    popen("kitty")
            elif app == "obsidian":    popen("obsidian",
                                            "--enable-features=UseOzonePlatform,WaylandWindowDecorations",
                                            "--ozone-platform=wayland", "%U")
            elif app == "spotify":     popen("spotify",
                                            "--enable-features=UseOzonePlatform,WaylandWindowDecorations",
                                            "--ozone-platform=wayland", "%U")

        def _build_parser() -> argparse.ArgumentParser:
            p   = argparse.ArgumentParser(prog="eww-ctl", description="Unified eww helper")
            sub = p.add_subparsers(dest="cmd", required=True)

            def _s(name): return sub.add_parser(name)
            def _a(parser, *args, **kw): parser.add_argument(*args, **kw)

            for name, choices in [
                ("battery",    ["icon", "percent"]),
                ("brightness", ["icon"]),
                ("sunsetr",    ["toggle"]),
                ("volume",     ["icon"]),
                ("wifi",       ["icon", "name"]),
                ("vpn",        ["toggle"]),
                ("colors",     ["generate"]),
                ("quotes",     ["quote", "author", "update"]),
                ("sysinfo",    ["mem", "cpu"]),
                ("task",       ["up", "cpuavg", "disk", "mem", "swap"]),
                ("weather",    ["getdata", "icon", "city", "country", "temp", "hex", "stat"]),
                ("music",      ["next", "previous", "toggle", "title", "artist", "album",
                                "status", "statusicon", "player", "coverloc",
                                "time", "length", "percent", "duration"]),
                ("todo",       ["apri", "aprinum", "otherpri", "otherprinum",
                                "adaptive", "adaptivenum", "totnum", "appoint", "appoint-time"]),
            ]:
                _a(_s(name), "action", choices=choices)

            _s("calendar")
            _s("workspace")
            _s("pfp")

            _a(_s("popup"), "window")
            _a(_s("open"),  "app")

            nof = _s("notif")
            ns  = nof.add_subparsers(dest="action", required=True)
            ns.add_parser("popup-listen")
            ns.add_parser("center-listen")
            ns.add_parser("dismiss-all")
            ns.add_parser("mark-read")
            ns.add_parser("dnd-toggle")
            ns.add_parser("icon")
            _a(ns.add_parser("dismiss"), "id")

            return p

        _DISPATCH = {
            "battery":    cmd_battery,
            "brightness": cmd_brightness,
            "sunsetr":    cmd_sunsetr,
            "volume":     cmd_volume,
            "wifi":       cmd_wifi,
            "vpn":        cmd_vpn,
            "calendar":   cmd_calendar,
            "colors":     cmd_colors,
            "workspace":  cmd_workspace,
            "music":      cmd_music,
            "pfp":        cmd_pfp,
            "quotes":     cmd_quotes,
            "sysinfo":    cmd_sysinfo,
            "task":       cmd_task,
            "todo":       cmd_todo,
            "weather":    cmd_weather,
            "notif":      cmd_notif,
            "popup":      cmd_popup,
            "open":       cmd_open,
        }

        if __name__ == "__main__":
            args = _build_parser().parse_args()
            _DISPATCH[args.cmd](args)
      '';

      script = pkgs.writeShellScriptBin "eww-ctl" ''
        export EWW_QUOTES_FILE="${quotes-json}"
        exec ${pkgs.python3}/bin/python3 ${python-script} "$@"
      '';
    in
    script;
in
{
  flake.nixosModules.eww =
    {
      inputs,
      config,
      ...
    }:
    let
      username = config.my.username;
    in
    {
      age.secrets.weather = {
        file = "${inputs.secrets}/misc/weather.age";
        owner = username;
      };

      home-manager.users.${username} =
        { pkgs, ... }:
        let
          eww-ctl = mkEwwCtl { inherit pkgs; };
        in
        {
          home.packages = with pkgs; [
            eww-ctl
            eww
            procps
            pwvucontrol
            playerctl
            brightnessctl
            wireplumber
            networkmanager
            networkmanagerapplet
            inotify-tools
            jq
            dbus
            libnotify
            curl
            ffmpeg-headless
          ];

          colors.onReload = [ "eww-ctl colors generate" ];

          xdg.configFile = {
            "eww/eww.yuck".text = /* yuck */ ''
              (defpoll hour               :interval "1s"  "date '+%H'")
              (defpoll min                :interval "1s"  "date '+%M'")
              (defpoll current-volume     :interval "1s"
                "wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf \"%d\", $2 * 100}'")
              (defpoll volume-icon        :interval "1s"  "eww-ctl volume icon")
              (defpoll current-brightness :interval "2s"
                "brightnessctl -m | awk -F, '{print substr($4, 0, length($4)-1)}'")
              (defpoll brightness-icon    :interval "2s"  "eww-ctl brightness icon")
              (defpoll battery-capacity   :interval "1s"  "eww-ctl battery percent")

              (include "./bar/eww.yuck")
              (include "./dashboard/eww.yuck")
              (include "./notifications/eww.yuck")
            '';

            "eww/eww.css".text = /* css */ ''
              @import "colors.css";
              @import "bar/eww.css";
              @import "dashboard/eww.css";
              @import "notifications/eww.css";
            '';

            "eww/assets" = {
              source = ./assets;
              recursive = true;
            };
          };

          systemd.user.services.battery-monitor = {
            Unit.Description = "Battery low notification";
            Service = {
              Type = "oneshot";
              ExecStart = pkgs.writeShellScript "battery-monitor" ''
                bat=/sys/class/power_supply/BAT0
                per=$(cat "$bat/capacity")
                status=$(cat "$bat/status")
                [ "$status" = "Charging" ] && exit 0

                lock_dir=/tmp/battery-notified
                notify_once() {
                  local threshold="$1" lock="$lock_dir/$1"
                  mkdir -p "$lock_dir"
                  if [ ! -f "$lock" ]; then
                    touch "$lock"
                    ${pkgs.libnotify}/bin/notify-send -a "Battery" -u critical \
                      -i "battery-low" "Battery Low" "Connect Charger (''${per}%)"
                  fi
                }

                if [ "$per" -gt 20 ]; then
                  rm -rf "$lock_dir"
                  exit 0
                fi

                if   [ "$per" -le 5  ]; then notify_once "5"
                elif [ "$per" -le 10 ]; then notify_once "10"
                elif [ "$per" -le 20 ]; then notify_once "20"
                fi
              '';
            };
          };

          systemd.user.timers.battery-monitor = {
            Unit.Description = "Battery monitor timer";
            Timer = {
              OnBootSec = "1min";
              OnUnitActiveSec = "1min";
              Unit = "battery-monitor.service";
            };
            Install.WantedBy = [ "timers.target" ];
          };

          systemd.user.services.eww-brightness-watcher = {
            Unit = {
              Description = "eww brightness OSD watcher";
              PartOf = [ "graphical-session.target" ];
              After = [ "graphical-session.target" ];
            };
            Service = {
              Type = "simple";
              ExecStart = pkgs.writeShellScript "eww-brightness-watcher" ''
                bright_file=$(ls /sys/class/backlight/*/brightness 2>/dev/null | head -1)
                [ -z "$bright_file" ] && exit 1
                max_file=$(ls /sys/class/backlight/*/max_brightness 2>/dev/null | head -1)
                lock=/tmp/eww-brightness-osd-open
                token_file=/tmp/eww-brightness-osd-token
                rm -f "$lock"

                ${pkgs.inotify-tools}/bin/inotifywait -q -m -e modify "$bright_file" 2>/dev/null \
                  | while IFS= read -r _; do
                      val=$(cat "$bright_file")
                      max=$(cat "$max_file")
                      pct=$(( val * 100 / max ))
                      ${pkgs.eww}/bin/eww update current-brightness="$pct"
                      ${pkgs.eww}/bin/eww update brightness-icon="$(eww-ctl brightness icon)"
                      if [ ! -f "$lock" ]; then
                        touch "$lock"
                        ${pkgs.eww}/bin/eww open brightness-osd 2>/dev/null || true
                      fi
                      token=$RANDOM$RANDOM
                      echo "$token" > "$token_file"
                      ( my_token="$token"
                        sleep 2
                        if [ "$(cat "$token_file" 2>/dev/null)" = "$my_token" ]; then
                          ${pkgs.eww}/bin/eww close brightness-osd 2>/dev/null || true
                          rm -f "$lock"
                        fi
                      ) &
                    done
              '';
              Restart = "on-failure";
              RestartSec = "2s";
            };
            Install.WantedBy = [ "graphical-session.target" ];
          };

          systemd.user.services.eww-volume-watcher = {
            Unit = {
              Description = "eww volume OSD watcher";
              PartOf = [ "graphical-session.target" ];
              After = [ "graphical-session.target" ];
            };
            Service = {
              Type = "simple";
              ExecStart = pkgs.writeShellScript "eww-volume-watcher" ''
                lock=/tmp/eww-volume-osd-open
                token_file=/tmp/eww-volume-osd-token
                rm -f "$lock"
                prev_vol=""

                ${pkgs.pulseaudio}/bin/pactl subscribe 2>/dev/null \
                  | grep --line-buffered "sink" \
                  | while IFS= read -r _; do
                      vol=$(${pkgs.wireplumber}/bin/wpctl get-volume @DEFAULT_AUDIO_SINK@ \
                            | awk '{printf "%d", $2 * 100}')
                      [ "$vol" = "$prev_vol" ] && continue
                      prev_vol="$vol"
                      icon=$(eww-ctl volume icon)
                      ${pkgs.eww}/bin/eww update current-volume="$vol"
                      ${pkgs.eww}/bin/eww update volume-icon="$icon"
                      if [ ! -f "$lock" ]; then
                        touch "$lock"
                        ${pkgs.eww}/bin/eww open volume-osd 2>/dev/null || true
                      fi
                      token=$RANDOM$RANDOM
                      echo "$token" > "$token_file"
                      ( my_token="$token"
                        sleep 2
                        if [ "$(cat "$token_file" 2>/dev/null)" = "$my_token" ]; then
                          ${pkgs.eww}/bin/eww close volume-osd 2>/dev/null || true
                          rm -f "$lock"
                        fi
                      ) &
                    done
              '';
              Restart = "on-failure";
              RestartSec = "2s";
            };
            Install.WantedBy = [ "graphical-session.target" ];
          };
        };
    };
}
