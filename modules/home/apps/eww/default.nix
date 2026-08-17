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
            elif args.action == "connected":
                print("true" if vpn_connected() else "false")

        def cmd_calendar(args):
            print(int(run(["date", "+%m"])) - 1)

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
            "title": "Nothing Playing", "artist": "Offline", "statusicon": "",
            "coverloc": str(_FALLBACK_COVER), "duration": "0",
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
            elif action == "coverloc":   print(music_cover(player))
            elif action == "duration":   print(music_percent(player))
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
                    return sum(fields), fields[3]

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
            if   args.action == "icon":    print(_weather_get("weather-icon",    "󰖐"))
            elif args.action == "city":    print(_weather_get("weather-city",    "South Orange"))
            elif args.action == "country": print(_weather_get("weather-country", "US"))
            elif args.action == "temp":    print(_weather_get("weather-degree",  "--°F"))
            elif args.action == "hex":     print(_weather_get("weather-hex",     "#A9B1D6"))
            elif args.action == "stat":    print(_weather_get("weather-stat",    "Unavailable"))

        def _eww_open(w: str) -> bool:
            return w in run(["eww", "active-windows"])

        _NOTIF_ICONS = {
          "none":                     "\ue7f4",
          "notification":             "\uf4fe",
          "dnd-none":                 "\ue7f6",
          "dnd-notification":         "\ue994",
          "inhibited-none":           "\ueec0",
          "inhibited-notification":   "\ue004",
          "dnd-inhibited-none":       "\ue7f8",
          "dnd-inhibited-notification": "\ue7f7",
        }

        def cmd_notif(args):
            if args.action == "listen":
                proc = subprocess.Popen(
                    ["swaync-client", "-swb"],
                    stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
                )
                for line in proc.stdout:
                    line = line.strip()
                    if not line:
                        continue
                    try:
                        data = json.loads(line)
                    except json.JSONDecodeError:
                        continue
                    icon = _NOTIF_ICONS.get(data.get("alt", "none"), "\ue7f4")
                    print(json.dumps({"icon": icon, "tooltip": data.get("tooltip", "")}), flush=True)

        def cmd_popup(args):
            window = args.window

            if window == "wifi":
                popen("nm-connection-editor"); return

            if window == "audio":
                popen("pwvucontrol"); return

            if window == "bars":
                bars = ["bar0", "bar1"]
                for b in bars:
                    if not _eww_open(b):
                        popen("eww", "open", b)
                    else:
                        popen("eww", "close", b)
                return

            if _eww_open(window): popen("eww", "close", window)
            else:                 popen("eww", "open",  window)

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
                ("vpn",        ["toggle", "connected"]),
                ("quotes",     ["quote", "author"]),
                ("sysinfo",    ["mem", "cpu"]),
                ("task",       ["up", "cpuavg", "disk", "mem", "swap"]),
                ("weather",    ["icon", "city", "country", "temp", "hex", "stat"]),
                ("music",      ["next", "previous", "toggle", "title", "artist",
                                "statusicon", "coverloc", "duration"]),
            ]:
                _a(_s(name), "action", choices=choices)

            _s("calendar")
            _s("workspace")
            _s("pfp")

            popup_sp = _s("popup")
            _a(popup_sp, "window")

            nof = _s("notif")
            ns  = nof.add_subparsers(dest="action", required=True)
            ns.add_parser("listen")

            return p

        _DISPATCH = {
            "battery":    cmd_battery,
            "brightness": cmd_brightness,
            "sunsetr":    cmd_sunsetr,
            "volume":     cmd_volume,
            "wifi":       cmd_wifi,
            "vpn":        cmd_vpn,
            "calendar":   cmd_calendar,
            "workspace":  cmd_workspace,
            "music":      cmd_music,
            "pfp":        cmd_pfp,
            "quotes":     cmd_quotes,
            "sysinfo":    cmd_sysinfo,
            "task":       cmd_task,
            "weather":    cmd_weather,
            "popup":      cmd_popup,
            "notif": cmd_notif,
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
  flake.modules.eww = {
    system = { inputs, config, ... }: {
      age.secrets.weather = {
        file = "${inputs.secrets}/misc/weather.age";
        owner = config.my.username;
      };
    };

    home =
      { inputs, pkgs, ... }:
      let
        eww-ctl = mkEwwCtl { inherit pkgs; };

        feather-font = pkgs.stdenvNoCC.mkDerivation {
          pname = "feather-font";
          version = "1.0.0";
          src = pkgs.fetchFromGitHub {
            owner = "AT-UI";
            repo = "feather-font";
            rev = "master";
            hash = "sha256-W4CHvOEOYkhBtwfphuDIosQSOgEKcs+It9WPb2Au0jo";
          };
          installPhase = ''
            mkdir -p $out/share/fonts/truetype
            cp src/fonts/feather.ttf $out/share/fonts/truetype/feather.ttf
          '';
        };

        eww-generate-colors = pkgs.writeShellScriptBin "eww-generate-colors" ''
          set -euo pipefail
          log=/tmp/eww-colors.log
          echo "Generating eww colors at $(date)" >> "$log"
          if [ ! -f "$HOME/.cache/wal/colors.sh" ]; then
            echo "ERROR: ~/.cache/wal/colors.sh not found!" >> "$log"; exit 1
          fi
          set +u; source "$HOME/.cache/wal/colors.sh"; set -u
          cat > "$HOME/.config/eww/colors.css" << EOF
          /* Pywal colors for eww */
          /* Generated at $(date) */
          @define-color background ''${background};
          @define-color foreground ''${foreground};
          @define-color cursor     ''${cursor};
          @define-color color0     ''${color0};
          @define-color color1     ''${color1};
          @define-color color2     ''${color2};
          @define-color color3     ''${color3};
          @define-color color4     ''${color4};
          @define-color color5     ''${color5};
          @define-color color6     ''${color6};
          @define-color color7     ''${color7};
          @define-color color8     ''${color8};
          @define-color color9     ''${color9};
          @define-color color10    ''${color10};
          @define-color color11    ''${color11};
          @define-color color12    ''${color12};
          @define-color color13    ''${color13};
          @define-color color14    ''${color14};
          @define-color color15    ''${color15};
          EOF
          echo "Eww colors written and config reloaded" >> "$log"
        '';
      in
      {
        home.packages = with pkgs; [
          eww-ctl

          eww-generate-colors
          eww
          procps
          pwvucontrol
          playerctl
          brightnessctl
          wireplumber
          networkmanager
          nmgui
          networkmanagerapplet
          imagemagick
          curl
          ffmpeg

          # Fonts
          maple-mono.NF-CN-unhinted
          font-awesome
          (google-fonts.override { fonts = [ "Pacifico" ]; })
          comic-mono
          material-symbols
          feather-font
        ];

        fonts.fontconfig.enable = true;
        colors.onReload = [ "eww-generate-colors" ];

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
            (defpoll battery-icon       :interval "1s" "eww-ctl battery icon")
            (defpoll battery-capacity   :interval "1s"  "eww-ctl battery percent")

            (include "./bar/eww.yuck")
            (include "./dashboard/eww.yuck")
            (include "./quickpanel/eww.yuck")
          '';

          "eww/eww.css".text = /* css */ ''
            @import "colors.css";
            @import "bar/eww.css";
            @import "dashboard/eww.css";
            @import "quickpanel/eww.css";
          '';

          "eww/assets" = {
            source = ./assets;
            recursive = true;
          };
        };
      };
  };
}
