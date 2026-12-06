#!/usr/bin/env python3
"""Interactive swaybar status command for date/time, audio, battery, Bluetooth, Wi-Fi, and hotspot."""

from datetime import datetime
import glob
import html
import json
import os
import re
import signal
import subprocess
import sys
import threading

REFRESH_INTERVAL_SEC = 5

THEME_STATE_FILE = os.path.expanduser("~/.config/sway/current-theme.json")

BG_DEFAULT = "#1e1f1e"
BG_ACTIVE = "#ef934d"
BORDER_SUBTLE = "#3b403c"
FG_DEFAULT = "#f4decd"
FG_MUTED = "#a89f91"
FG_DARK = "#0f0f0f"
FG_ORANGE = "#ef934d"
FG_GREEN = "#7ec97e"
FG_BLUE = "#71b4d6"
FG_NET = "#e28dc6"
FG_RED = "#f16e65"


def load_theme_colors() -> None:
    """Reload bar colors from current-theme.json if present."""
    global BG_DEFAULT, BG_ACTIVE, BORDER_SUBTLE, FG_DEFAULT, FG_MUTED
    global FG_DARK, FG_ORANGE, FG_GREEN, FG_BLUE, FG_NET, FG_RED
    try:
        with open(THEME_STATE_FILE, encoding="utf-8") as f:
            t = json.load(f)
    except Exception:
        return

    BG_ACTIVE = t.get("accent", BG_ACTIVE)
    FG_DEFAULT = t.get("fg", FG_DEFAULT)
    FG_MUTED = t.get("muted", FG_MUTED)
    FG_DARK = t.get("on_accent", FG_DARK)
    FG_ORANGE = t.get("accent", FG_ORANGE)
    FG_GREEN = t.get("green", FG_GREEN)
    FG_BLUE = t.get("blue", FG_BLUE)
    yellow = t.get("yellow", FG_NET)
    FG_NET = t.get("magenta", FG_NET) if yellow == FG_ORANGE else yellow
    FG_RED = t.get("red", FG_RED)

refresh_event = threading.Event()
hotspot_lock = threading.Lock()
hotspot_busy = False


def run_cmd(args: list[str]) -> tuple[int, str]:
    """Run a command and return (returncode, stdout)."""
    try:
        res = subprocess.run(
            args,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=5,
        )
        return res.returncode, res.stdout.strip()
    except Exception:
        return 1, ""


def launch_detached(args: list[str]) -> None:
    """Launch a GUI command detached from swaybar."""
    env = os.environ.copy()
    env.setdefault("QT_QPA_PLATFORMTHEME", "qt6ct")
    subprocess.Popen(
        args,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
        env=env,
    )


def get_wifi_device() -> str:
    """Return the first Wi-Fi interface name reported by NetworkManager."""
    rc, out = run_cmd(["nmcli", "-t", "-f", "DEVICE,TYPE", "device", "status"])
    if rc == 0:
        for line in out.splitlines():
            parts = line.split(":", 1)
            if len(parts) == 2 and parts[1] == "wifi":
                return parts[0]
    return ""


def is_ap_connection(conn_name: str) -> bool:
    """Check whether a NetworkManager connection profile is an AP/hotspot."""
    if conn_name == "Hotspot":
        return True
    rc, mode = run_cmd(
        ["nmcli", "-g", "802-11-wireless.mode", "connection", "show", conn_name]
    )
    return rc == 0 and mode == "ap"


def get_active_hotspot_name() -> str:
    """Return the active hotspot connection name, or empty string if inactive."""
    rc, out = run_cmd(["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show", "--active"])
    if rc != 0:
        return ""
    for line in out.splitlines():
        name, _, ctype = line.rpartition(":")
        if ctype == "802-11-wireless" and is_ap_connection(name):
            return name
    return ""


def get_saved_hotspot_name() -> str:
    """Return an existing saved hotspot connection name, or empty string if none."""
    rc, out = run_cmd(["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"])
    if rc != 0:
        return ""
    for line in out.splitlines():
        name, _, ctype = line.rpartition(":")
        if ctype == "802-11-wireless" and is_ap_connection(name):
            return name
    return ""


def toggle_hotspot() -> None:
    """Toggle hotspot on/off, creating a default Hotspot profile if none exists."""
    global hotspot_busy
    if not hotspot_lock.acquire(blocking=False):
        return
    try:
        hotspot_busy = True
        refresh_event.set()

        active_name = get_active_hotspot_name()
        if active_name:
            run_cmd(["nmcli", "connection", "down", active_name])
        else:
            run_cmd(["nmcli", "radio", "wifi", "on"])
            saved_name = get_saved_hotspot_name()
            if saved_name:
                rc, _ = run_cmd(["nmcli", "connection", "up", saved_name])
                if rc != 0:
                    wifi_dev = get_wifi_device()
                    if wifi_dev:
                        run_cmd(
                            [
                                "nmcli",
                                "device",
                                "wifi",
                                "hotspot",
                                "ifname",
                                wifi_dev,
                                "con-name",
                                "Hotspot",
                            ]
                        )
            else:
                wifi_dev = get_wifi_device()
                if wifi_dev:
                    run_cmd(
                        [
                            "nmcli",
                            "device",
                            "wifi",
                            "hotspot",
                            "ifname",
                            wifi_dev,
                            "con-name",
                            "Hotspot",
                        ]
                    )
    finally:
        hotspot_busy = False
        hotspot_lock.release()
        refresh_event.set()


def make_block(
    name: str,
    full_text: str,
    color: str,
    background: str = BG_DEFAULT,
    border: str = BORDER_SUBTLE,
    urgent: bool = False,
) -> dict:
    """Build a full-height swaybar status block flush with the bar edges."""
    pad = '<span size="2000"> </span>'
    escaped_text = html.escape(full_text.strip(), quote=False)
    block = {
        "name": name,
        "full_text": f" {pad}{escaped_text}{pad} ",
        "markup": "pango",
        "color": color,
        "background": background,
        "border": border,
        "border_top": 1 if urgent else 0,
        "border_bottom": 1 if urgent else 0,
        "border_left": 1,
        "border_right": 1 if urgent else 0,
        "separator": False,
        "separator_block_width": 0,
    }
    if urgent:
        block["urgent"] = True
    return block


def get_datetime_block() -> dict:
    """Build a minimalistic day, date, and 12-hour HH:MM time block."""
    now = datetime.now()
    text = f" 󰥔 {now.strftime('%a, %b %d · %I:%M %p')} "
    return make_block("datetime", text, FG_DEFAULT)


def get_volume_block() -> dict:
    """Build the clickable/scrollable volume status block via pactl."""
    rc_vol, vol_out = run_cmd(["pactl", "get-sink-volume", "@DEFAULT_SINK@"])
    rc_mute, mute_out = run_cmd(["pactl", "get-sink-mute", "@DEFAULT_SINK@"])

    if rc_vol != 0:
        return make_block("volume", " 󰕾 N/A ", FG_MUTED)

    match = re.search(r"(\d+)%", vol_out)
    vol = int(match.group(1)) if match else 0
    muted = rc_mute == 0 and "yes" in mute_out.lower()

    if muted:
        icon = "󰝟"
        text = f" {icon} Muted "
        color = FG_MUTED
    else:
        if vol == 0:
            icon = "󰕿"
        elif vol <= 65:
            icon = "󰖀"
        else:
            icon = "󰕾"
        text = f" {icon} {vol}% "
        color = FG_ORANGE if vol > 100 else FG_DEFAULT

    return make_block("volume", text, color)


def get_battery_block() -> dict:
    """Build the battery percentage block from sysfs."""
    bat_dirs = sorted(glob.glob("/sys/class/power_supply/BAT*"))
    if not bat_dirs:
        return make_block("battery", " 󰁹 N/A ", FG_MUTED)

    bat_dir = bat_dirs[0]
    try:
        with open(os.path.join(bat_dir, "capacity"), encoding="utf-8") as f:
            cap = int(f.read().strip())
    except Exception:
        cap = 0

    try:
        with open(os.path.join(bat_dir, "status"), encoding="utf-8") as f:
            status = f.read().strip()
    except Exception:
        status = "Unknown"

    urgent = False
    if status in ("Charging", "Full", "Not charging"):
        icon = "󰂄"
        color = FG_GREEN
    elif cap <= 15:
        icon = "󰂃"
        color = FG_RED
        urgent = True
    elif cap <= 40:
        icon = "󰁼"
        color = FG_ORANGE
    elif cap <= 75:
        icon = "󰂀"
        color = FG_DEFAULT
    else:
        icon = "󰁹"
        color = FG_DEFAULT

    return make_block(
        "battery",
        f" {icon} {cap}% ",
        color,
        border=FG_RED if urgent else BORDER_SUBTLE,
        urgent=urgent,
    )


def get_bluetooth_block() -> dict:
    """Build the clickable Bluetooth status block."""
    rc, out = run_cmd(["bluetoothctl", "show"])
    powered = rc == 0 and "Powered: yes" in out
    return make_block(
        "bluetooth",
        " 󰂯 BT " if powered else " 󰂲 BT ",
        FG_BLUE if powered else FG_MUTED,
    )


def is_ethernet_connected() -> bool:
    """Return True if any ethernet interface is currently connected."""
    rc, out = run_cmd(["nmcli", "-t", "-f", "TYPE,STATE", "device", "status"])
    if rc == 0:
        for line in out.splitlines():
            parts = line.split(":", 1)
            if len(parts) == 2 and parts[0] == "ethernet" and parts[1].startswith("connected"):
                return True
    return False


def get_wifi_block(hotspot_active: bool) -> dict:
    """Build the clickable network (Ethernet-priority / Wi-Fi) status block."""
    if is_ethernet_connected():
        return make_block("wifi", " 󰈀 Ethernet ", FG_NET)

    rc_radio, radio = run_cmd(["nmcli", "radio", "wifi"])
    if rc_radio == 0 and radio == "disabled":
        return make_block("wifi", " 󰤭 Wi-Fi Off ", FG_MUTED)

    active_ssid = ""
    if not hotspot_active:
        rc, out = run_cmd(["nmcli", "-t", "-f", "ACTIVE,SSID", "dev", "wifi"])
        if rc == 0:
            for line in out.splitlines():
                if line.startswith("yes:"):
                    active_ssid = line.split(":", 1)[1]
                    break

    if active_ssid:
        text = f" 󰤨 {active_ssid} "
        color = FG_NET
    else:
        text = " 󰤨 Wi-Fi "
        color = FG_DEFAULT

    return make_block("wifi", text, color)


def get_hotspot_block() -> tuple[dict, bool]:
    """Build the clickable Hotspot toggle block and return (block, is_active)."""
    if hotspot_busy:
        return make_block(
            "hotspot",
            " 󱄙 Hotspot... ",
            FG_DARK,
            background=BG_ACTIVE,
            border=BG_ACTIVE,
        ), False

    active = bool(get_active_hotspot_name())
    if active:
        return make_block(
            "hotspot",
            " 󱄙 Hotspot: ON ",
            FG_DARK,
            background=BG_ACTIVE,
            border=BG_ACTIVE,
        ), True

    return make_block("hotspot", " 󱄙 Hotspot ", FG_DEFAULT), False


def handle_click_events() -> None:
    """Listen for swaybar click events on stdin."""
    for raw_line in sys.stdin:
        line = raw_line.strip().lstrip("[").lstrip(",")
        if not line:
            continue
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue

        button = event.get("button")
        name = event.get("name")
        if name == "volume":
            if button == 1:
                launch_detached(["pavucontrol"])
            elif button in (2, 3):
                run_cmd(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"])
                refresh_event.set()
            elif button == 4:
                run_cmd(["pactl", "set-sink-volume", "@DEFAULT_SINK@", "+5%"])
                refresh_event.set()
            elif button == 5:
                run_cmd(["pactl", "set-sink-volume", "@DEFAULT_SINK@", "-5%"])
                refresh_event.set()
        elif button != 1:
            continue
        elif name == "bluetooth":
            launch_detached(["blueman-manager"])
        elif name == "wifi":
            launch_detached(["kcmshell6", "--desktopfile", "kcm_mobile_wifi", "kcm_mobile_wifi"])
        elif name == "hotspot":
            threading.Thread(target=toggle_hotspot, daemon=True).start()


def on_sigusr1(_signum, _frame) -> None:
    load_theme_colors()
    refresh_event.set()


def main() -> None:
    load_theme_colors()
    signal.signal(signal.SIGUSR1, on_sigusr1)
    sys.stdout.write(json.dumps({"version": 1, "click_events": True}) + "\n[\n")
    sys.stdout.flush()

    threading.Thread(target=handle_click_events, daemon=True).start()

    while True:
        hotspot_block, hotspot_active = get_hotspot_block()
        blocks = [
            get_datetime_block(),
            get_volume_block(),
            get_battery_block(),
            get_bluetooth_block(),
            get_wifi_block(hotspot_active),
            hotspot_block,
        ]
        sys.stdout.write(json.dumps(blocks) + ",\n")
        sys.stdout.flush()

        seconds_to_minute = max(0.5, 60 - datetime.now().second + 0.05)
        refresh_event.wait(timeout=min(REFRESH_INTERVAL_SEC, seconds_to_minute))
        refresh_event.clear()


if __name__ == "__main__":
    main()
