#!/usr/bin/env python3
"""Central theme switcher for Sway, zenith-shell, foot, fzf, Yazi, Neovim, GTK, Qt6/Dolphin, LibreWolf, and Zen."""

import configparser
import html
import json
import os
import re
import shutil
import subprocess
import sys

HOME = os.path.expanduser("~")
STATE_FILE = os.path.join(HOME, ".config/sway/current-theme.json")

CAELUS_GREYS = {
    "bg_deep": "#0f0f0f",
    "bg": "#141514",
    "surface": "#1e1f1e",
    "elevated": "#272a28",
    "border": "#3b403c",
    "on_accent": "#0f0f0f",
    "fg": "#f0f0f0",
    "fg_soft": "#d4d4d4",
    "muted": "#969696",
}

THEMES = {
    "caelus": {
        **CAELUS_GREYS,
        "id": "caelus",
        "name": "Caelus Orange (Default)",
        "fg": "#f4decd",
        "fg_soft": "#d9cdb5",
        "muted": "#a89f91",
        "accent": "#ef934d",
        "accent_bright": "#f4b585",
        "accent_alt": "#b56b34",
        "green": "#7ec97e",
        "green_bright": "#a4daa4",
        "blue": "#71b4d6",
        "blue_bright": "#b0d4e8",
        "magenta": "#e28dc6",
        "magenta_bright": "#ebadd6",
        "cyan": "#7ec9a3",
        "cyan_bright": "#abd4bf",
        "red": "#f16e65",
        "red_bright": "#ef968f",
        "yellow": "#ef934d",
        "yellow_bright": "#f4b585",
    },
    "sky-blue": {
        **CAELUS_GREYS,
        "id": "sky-blue",
        "name": "Sky Blue",
        "accent": "#5cc4f5",
        "accent_bright": "#96daf9",
        "accent_alt": "#358bb5",
        "green": "#72d49b",
        "green_bright": "#9fe3bc",
        "blue": "#5cc4f5",
        "blue_bright": "#96daf9",
        "magenta": "#b799f2",
        "magenta_bright": "#d1bff7",
        "cyan": "#68d8d6",
        "cyan_bright": "#9de6e5",
        "red": "#f07178",
        "red_bright": "#f59ca1",
        "yellow": "#ebd07a",
        "yellow_bright": "#f2e0a4",
    },
    "light-purple": {
        **CAELUS_GREYS,
        "id": "light-purple",
        "name": "Light Purple",
        "accent": "#c69eff",
        "accent_bright": "#dec7ff",
        "accent_alt": "#8e66cc",
        "green": "#89d6a3",
        "green_bright": "#b0e4c1",
        "blue": "#8eb8f5",
        "blue_bright": "#b7d2f9",
        "magenta": "#c69eff",
        "magenta_bright": "#dec7ff",
        "cyan": "#8cd6d0",
        "cyan_bright": "#b5e5e1",
        "red": "#f07c92",
        "red_bright": "#f5a6b5",
        "yellow": "#e8c488",
        "yellow_bright": "#f0d8af",
    },
    "crimson-maroon": {
        **CAELUS_GREYS,
        "id": "crimson-maroon",
        "name": "Crimson Maroon",
        "accent": "#d93b55",
        "accent_bright": "#ef7287",
        "accent_alt": "#8f2033",
        "green": "#85c78f",
        "green_bright": "#addbb4",
        "blue": "#7ea8d6",
        "blue_bright": "#abc7e5",
        "magenta": "#d96b94",
        "magenta_bright": "#e89cb8",
        "cyan": "#7bc2b5",
        "cyan_bright": "#a8d8cf",
        "red": "#d93b55",
        "red_bright": "#ef7287",
        "yellow": "#e39c64",
        "yellow_bright": "#edb991",
    },
    "monochrome": {
        **CAELUS_GREYS,
        "id": "monochrome",
        "name": "Monochrome (Black & White)",
        "fg": "#f2f2f2",
        "fg_soft": "#d4d4d4",
        "muted": "#8a8a8a",
        "accent": "#ededed",
        "accent_bright": "#ffffff",
        "accent_alt": "#a8a8a8",
        "green": "#dcdcdc",
        "green_bright": "#f2f2f2",
        "blue": "#c4c4c4",
        "blue_bright": "#e4e4e4",
        "magenta": "#b5b5b5",
        "magenta_bright": "#d8d8d8",
        "cyan": "#cfcfcf",
        "cyan_bright": "#ebebeb",
        "red": "#9e9e9e",
        "red_bright": "#c8c8c8",
        "yellow": "#f2f2f2",
        "yellow_bright": "#ffffff",
    },
    "light-green": {
        **CAELUS_GREYS,
        "id": "light-green",
        "name": "Light Green",
        "accent": "#82e39a",
        "accent_bright": "#b2f0c1",
        "accent_alt": "#4da665",
        "green": "#82e39a",
        "green_bright": "#b2f0c1",
        "blue": "#74c2d9",
        "blue_bright": "#a4d9e8",
        "magenta": "#d494c8",
        "magenta_bright": "#e4b8dc",
        "cyan": "#74dec2",
        "cyan_bright": "#a5ebd9",
        "red": "#eb7575",
        "red_bright": "#f2a4a4",
        "yellow": "#d7de7e",
        "yellow_bright": "#e7eba8",
    },
}

THEME_ORDER = [
    "caelus",
    "sky-blue",
    "light-purple",
    "crimson-maroon",
    "monochrome",
    "light-green",
]


def hex_to_rgb(h: str) -> str:
    h = h.lstrip("#")
    return f"{int(h[0:2], 16)},{int(h[2:4], 16)},{int(h[4:6], 16)}"


def hex_to_argb(h: str) -> str:
    return f"#ff{h.lstrip('#')}"


def hex_to_ansi_fg(h: str) -> str:
    h = h.lstrip("#")
    return f"\033[38;2;{int(h[0:2], 16)};{int(h[2:4], 16)};{int(h[4:6], 16)}m"


def hex_to_ansi_bg(h: str) -> str:
    h = h.lstrip("#")
    return f"\033[48;2;{int(h[0:2], 16)};{int(h[2:4], 16)};{int(h[4:6], 16)}m"


def read_active_id() -> str:
    try:
        with open(STATE_FILE, encoding="utf-8") as f:
            return json.load(f).get("id", "caelus")
    except Exception:
        return "caelus"


def resolve_theme(query: str) -> dict | None:
    q = query.strip()
    if q in THEMES:
        return THEMES[q]
    q_clean = re.sub(r"\s*\[active\]\s*$", "", q, flags=re.IGNORECASE)
    for tid in THEME_ORDER:
        t = THEMES[tid]
        if q_clean.lower() in (tid.lower(), t["name"].lower()):
            return t
    return None


def write_text(path: str, content: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)


def set_ini_value(path: str, section: str, key: str, value: str) -> None:
    """Update one INI value while leaving unrelated application settings intact."""
    try:
        with open(path, encoding="utf-8") as f:
            content = f.read()
    except FileNotFoundError:
        content = ""

    section_match = re.search(rf"(?m)^\[{re.escape(section)}\][ \t]*$", content)
    if section_match:
        section_end = re.search(r"(?m)^\[[^\]\n]+\][ \t]*$", content[section_match.end():])
        end = section_match.end() + section_end.start() if section_end else len(content)
        body = content[section_match.end():end]
        updated, count = re.subn(
            rf"(?m)^{re.escape(key)}[ \t]*=[^\n]*$",
            f"{key}={value}",
            body,
            count=1,
        )
        if not count:
            updated = f"\n{key}={value}" + body
        content = content[:section_match.end()] + updated + content[end:]
    else:
        content = content.rstrip("\n") + f"\n\n[{section}]\n{key}={value}\n"

    write_text(path, content)


def update_sway_visuals(t: dict) -> None:
    path = os.path.join(HOME, ".config/sway/visuals")
    if not os.path.exists(path):
        return
    with open(path, encoding="utf-8") as f:
        text = f.read()

    client_block = (
        f"client.focused            {t['accent']} {t['bg']} {t['fg']} {t['accent']} {t['accent']}\n"
        f"client.focused_inactive   {t['surface']} {t['bg']} {t['fg']} {t['surface']} {t['surface']}\n"
        f"client.unfocused          {t['surface']} {t['bg']} {t['fg']} {t['surface']} {t['surface']}\n"
        f"client.urgent             {t['red']} {t['bg']} {t['fg']} {t['red']} {t['red']}\n"
        f"client.placeholder        {t['surface']} {t['bg']} {t['fg']} {t['surface']} {t['surface']}"
    )
    text = re.sub(
        r"client\.focused\b.*?client\.placeholder[^\n]*",
        client_block,
        text,
        count=1,
        flags=re.DOTALL,
    )
    write_text(path, text)


def update_foot(t: dict) -> None:
    path = os.path.join(HOME, ".config/foot/foot.ini")
    if not os.path.exists(path):
        return
    with open(path, encoding="utf-8") as f:
        text = f.read()

    colors_section = (
        "[colors-dark]\n"
        "alpha=1\n"
        f"background={t['bg_deep'].lstrip('#')}\n"
        f"foreground={t['fg'].lstrip('#')}\n\n"
        "# black\n"
        f"regular0 = {t['surface'].lstrip('#')}\n"
        f"bright0  = {t['border'].lstrip('#')}\n\n"
        "# red\n"
        f"regular1 = {t['red'].lstrip('#')}\n"
        f"bright1  = {t['red_bright'].lstrip('#')}\n\n"
        "# green\n"
        f"regular2 = {t['green'].lstrip('#')}\n"
        f"bright2  = {t['green_bright'].lstrip('#')}\n\n"
        "# yellow\n"
        f"regular3 = {t['yellow'].lstrip('#')}\n"
        f"bright3  = {t['yellow_bright'].lstrip('#')}\n\n"
        "# blue\n"
        f"regular4 = {t['blue'].lstrip('#')}\n"
        f"bright4  = {t['blue_bright'].lstrip('#')}\n\n"
        "# magenta\n"
        f"regular5 = {t['magenta'].lstrip('#')}\n"
        f"bright5  = {t['magenta_bright'].lstrip('#')}\n\n"
        "# cyan\n"
        f"regular6 = {t['cyan'].lstrip('#')}\n"
        f"bright6  = {t['cyan_bright'].lstrip('#')}\n\n"
        "# white\n"
        f"regular7 = {t['fg_soft'].lstrip('#')}\n"
        f"bright7  = {t['fg'].lstrip('#')}\n"
    )
    text = re.sub(r"\[colors-dark\].*", colors_section, text, count=1, flags=re.DOTALL)
    write_text(path, text)


def update_palette_conf(t: dict) -> None:
    path = os.path.join(HOME, ".config/sway/palette.conf")
    content = (
        f"# {t['name']} palette for zenith-shell\n"
        f"set $theme_bg      {t['bg']}\n"
        f"set $theme_fg      {t['fg']}\n"
        f"set $theme_accent  {t['accent']}\n"
        f"set $theme_muted   {t['muted']}\n"
        f"set $theme_border  {t['border']}\n"
        f"set $theme_urgent  {t['red']}\n"
        f"set $theme_ink     {t['on_accent']}\n"
    )
    write_text(path, content)


def update_yazi(t: dict) -> None:
    path = os.path.join(HOME, ".config/yazi/theme.toml")
    content = f"""# {t['name']} theme for Yazi

[mgr]
cwd = {{ fg = "{t['accent_bright']}" }}

find_keyword  = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}
find_position = {{ fg = "{t['accent']}", bg = "reset", italic = true }}

symlink_target = {{ fg = "{t['cyan']}", italic = true }}

marker_copied   = {{ fg = "{t['green']}", bg = "{t['green']}" }}
marker_cut      = {{ fg = "{t['red']}", bg = "{t['red']}" }}
marker_marked   = {{ fg = "{t['blue']}", bg = "{t['blue']}" }}
marker_selected = {{ fg = "{t['accent']}", bg = "{t['accent']}" }}

count_copied   = {{ fg = "{t['on_accent']}", bg = "{t['green']}" }}
count_cut      = {{ fg = "{t['on_accent']}", bg = "{t['red']}" }}
count_selected = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}

border_style = {{ fg = "{t['border']}" }}

[tabs]
active   = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}
inactive = {{ fg = "{t['fg']}", bg = "{t['elevated']}" }}

[mode]
normal_main = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}
normal_alt  = {{ fg = "{t['accent']}", bg = "{t['elevated']}" }}

select_main = {{ fg = "{t['on_accent']}", bg = "{t['magenta']}" }}
select_alt  = {{ fg = "{t['magenta']}", bg = "{t['elevated']}" }}

unset_main = {{ fg = "{t['on_accent']}", bg = "{t['red']}" }}
unset_alt  = {{ fg = "{t['red']}", bg = "{t['elevated']}" }}

[indicator]
parent  = {{ fg = "{t['fg']}", bg = "{t['elevated']}" }}
current = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}
preview = {{ underline = true }}

[status]
perm_sep   = {{ fg = "{t['border']}" }}
perm_type  = {{ fg = "{t['green']}" }}
perm_read  = {{ fg = "{t['accent']}" }}
perm_write = {{ fg = "{t['red']}" }}
perm_exec  = {{ fg = "{t['cyan']}" }}

progress_label  = {{ fg = "{t['fg']}" }}
progress_normal = {{ fg = "{t['accent']}", bg = "{t['surface']}" }}
progress_error  = {{ fg = "{t['red']}", bg = "{t['surface']}" }}

[which]
border          = {{ fg = "{t['accent']}" }}
mask            = {{ bg = "{t['bg_deep']}" }}
cand            = {{ fg = "{t['accent']}" }}
rest            = {{ fg = "{t['muted']}" }}
desc            = {{ fg = "{t['fg']}" }}
separator_style = {{ fg = "{t['border']}" }}

[confirm]
border  = {{ fg = "{t['accent']}" }}
title   = {{ fg = "{t['accent_bright']}" }}
body    = {{ fg = "{t['fg']}" }}
list    = {{ fg = "{t['fg_soft']}" }}
btn_yes = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}
btn_no  = {{ fg = "{t['fg']}", bg = "{t['elevated']}" }}

[spot]
border   = {{ fg = "{t['accent']}" }}
title    = {{ fg = "{t['accent_bright']}" }}
tbl_col  = {{ fg = "{t['accent']}" }}
tbl_cell = {{ fg = "{t['on_accent']}", bg = "{t['accent_bright']}" }}

[notify]
title_info  = {{ fg = "{t['green']}" }}
title_warn  = {{ fg = "{t['accent']}" }}
title_error = {{ fg = "{t['red']}" }}

[pick]
border   = {{ fg = "{t['accent']}" }}
active   = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}
inactive = {{ fg = "{t['fg']}" }}

[input]
border   = {{ fg = "{t['accent']}" }}
title    = {{ fg = "{t['accent_bright']}" }}
value    = {{ fg = "{t['fg']}" }}
selected = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}

[cmp]
border   = {{ fg = "{t['accent']}" }}
active   = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}
inactive = {{ fg = "{t['fg']}" }}

[tasks]
border  = {{ fg = "{t['accent']}" }}
title   = {{ fg = "{t['accent_bright']}" }}
hovered = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}

[help]
border  = {{ fg = "{t['accent']}" }}
chord   = {{ fg = "{t['accent']}" }}
action  = {{ fg = "{t['fg']}" }}
hovered = {{ fg = "{t['on_accent']}", bg = "{t['accent']}" }}

[filetype]
rules = [
\t{{ mime = "image/*", fg = "{t['accent_bright']}" }},
\t{{ mime = "{{audio,video}}/*", fg = "{t['magenta']}" }},
\t{{ mime = "application/{{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}}", fg = "{t['red']}" }},
\t{{ mime = "application/{{pdf,doc,rtf}}", fg = "{t['cyan']}" }},
\t{{ mime = "vfs/{{absent,stale}}", fg = "{t['muted']}" }},
\t{{ url = "*", is = "orphan", fg = "{t['fg']}", bg = "{t['red']}" }},
\t{{ url = "*", is = "exec",   fg = "{t['green']}" }},
\t{{ url = "*", is = "dummy",  fg = "{t['fg']}", bg = "{t['red']}" }},
\t{{ url = "*/", is = "dummy", fg = "{t['fg']}", bg = "{t['red']}" }},
\t{{ url = "*/", fg = "{t['accent']}" }},
\t{{ url = "*",  fg = "{t['fg']}" }},
]
"""
    write_text(path, content)


def update_gtk(t: dict) -> None:
    gtk_settings = (
        "[Settings]\n"
        "gtk-application-prefer-dark-theme=true\n"
        "gtk-cursor-theme-name=Bibata-Original-Ice\n"
        "gtk-cursor-theme-size=25\n"
        "gtk-font-name=Noto Sans, 10\n"
        "gtk-icon-theme-name=breeze-dark\n"
        "gtk-theme-name=caelus\n"
    )
    for version in ("gtk-3.0", "gtk-4.0"):
        write_text(os.path.join(HOME, f".config/{version}/settings.ini"), gtk_settings)

    gtk3 = f"""/* {t['name']} theme overrides for GTK3 */
@define-color accent_color {t['accent']};
@define-color accent_bg_color {t['accent']};
@define-color accent_fg_color {t['on_accent']};
@define-color theme_bg_color {t['surface']};
@define-color theme_base_color {t['bg']};
@define-color theme_fg_color {t['fg']};
@define-color theme_text_color {t['fg']};
@define-color theme_selected_bg_color {t['accent']};
@define-color theme_selected_fg_color {t['on_accent']};

window, dialog, .background {{
  background-color: {t['surface']};
  color: {t['fg']};
}}

headerbar, menubar, .titlebar {{
  background-color: {t['bg_deep']};
  color: {t['fg']};
  border-color: {t['border']};
}}

selection, *:selected,
treeview.view:selected, row:selected,
modelbutton:hover, menuitem:hover {{
  background-color: {t['accent']};
  color: {t['on_accent']};
}}

entry:focus, textview:focus, spinbutton:focus {{
  border-color: {t['accent']};
}}

button.suggested-action, switch:checked slider,
check:checked, radio:checked, progressbar progress, scale highlight {{
  background-color: {t['accent']};
  border-color: {t['accent']};
  color: {t['on_accent']};
}}
"""
    write_text(os.path.join(HOME, ".config/gtk-3.0/gtk.css"), gtk3)

    gtk4 = f"""/* {t['name']} palette for GTK4 / libadwaita */
@define-color accent_color {t['accent']};
@define-color accent_bg_color {t['accent']};
@define-color accent_fg_color {t['on_accent']};

@define-color destructive_color {t['red']};
@define-color destructive_bg_color {t['red']};
@define-color destructive_fg_color {t['on_accent']};

@define-color success_color {t['green']};
@define-color success_bg_color {t['green']};
@define-color success_fg_color {t['on_accent']};

@define-color warning_color {t['accent']};
@define-color warning_bg_color {t['accent']};
@define-color warning_fg_color {t['on_accent']};

@define-color error_color {t['red']};
@define-color error_bg_color {t['red']};
@define-color error_fg_color {t['on_accent']};

@define-color window_bg_color {t['surface']};
@define-color window_fg_color {t['fg']};

@define-color view_bg_color {t['bg']};
@define-color view_fg_color {t['fg']};

@define-color headerbar_bg_color {t['bg_deep']};
@define-color headerbar_fg_color {t['fg']};
@define-color headerbar_border_color {t['border']};
@define-color headerbar_backdrop_color {t['bg']};
@define-color headerbar_shade_color rgba(0, 0, 0, 0.36);

@define-color card_bg_color {t['elevated']};
@define-color card_fg_color {t['fg']};
@define-color card_shade_color rgba(0, 0, 0, 0.36);

@define-color dialog_bg_color {t['surface']};
@define-color dialog_fg_color {t['fg']};

@define-color popover_bg_color {t['surface']};
@define-color popover_fg_color {t['fg']};

@define-color sidebar_bg_color {t['bg']};
@define-color sidebar_fg_color {t['fg_soft']};
@define-color sidebar_backdrop_color {t['bg']};
@define-color sidebar_shade_color rgba(0, 0, 0, 0.36);

@define-color shade_color rgba(0, 0, 0, 0.36);
@define-color scrollbar_outline_color rgba(0, 0, 0, 0.5);
"""
    write_text(os.path.join(HOME, ".config/gtk-4.0/gtk.css"), gtk4)

    if os.environ.get("DBUS_SESSION_BUS_ADDRESS") and shutil.which("gsettings"):
        for key, value in (
            ("color-scheme", "prefer-dark"),
            ("gtk-theme", "caelus"),
            ("icon-theme", "breeze-dark"),
            ("cursor-theme", "Bibata-Original-Ice"),
            ("cursor-size", "25"),
        ):
            subprocess.run(
                ["gsettings", "set", "org.gnome.desktop.interface", key, value],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                check=False,
            )


def update_qt_and_kde(t: dict) -> None:
    qt6ct_config = os.path.join(HOME, ".config/qt6ct/qt6ct.conf")
    config = configparser.ConfigParser(interpolation=None)
    config.optionxform = str
    config.read(qt6ct_config)
    if not config.has_section("Appearance"):
        config.add_section("Appearance")
    appearance = config["Appearance"]
    appearance["color_scheme_path"] = f"{HOME}/.config/qt6ct/colors/caelus.conf"
    appearance["custom_palette"] = "true"
    appearance["icon_theme"] = "breeze-dark"
    appearance["style"] = "Breeze"
    if not config.has_section("Fonts"):
        config["Fonts"] = {
            "fixed": '"B612 Mono,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"',
            "general": '"Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"',
        }
    if not config.has_section("Interface"):
        config["Interface"] = {
            "activate_item_on_single_click": "1",
            "buttonbox_layout": "0",
            "cursor_flash_time": "1000",
            "dialog_buttons_have_icons": "1",
            "double_click_interval": "400",
            "keyboard_scheme": "2",
            "menus_have_icons": "true",
            "show_shortcuts_in_context_menus": "true",
            "toolbutton_style": "4",
            "underline_shortcut": "1",
            "wheel_scroll_lines": "3",
        }
    os.makedirs(os.path.dirname(qt6ct_config), exist_ok=True)
    with open(qt6ct_config, "w", encoding="utf-8") as f:
        config.write(f, space_around_delimiters=False)

    fg = hex_to_argb(t["fg"])
    muted = hex_to_argb(t["muted"])
    btn = hex_to_argb(t["elevated"])
    light = hex_to_argb(t["border"])
    dark = hex_to_argb(t["bg"])
    mid = hex_to_argb(t["surface"])
    window = hex_to_argb(t["surface"])
    shadow = hex_to_argb(t["bg_deep"])
    accent = hex_to_argb(t["accent"])
    accent_alt = hex_to_argb(t["accent_alt"])
    on_accent = hex_to_argb(t["on_accent"])
    link = hex_to_argb(t["blue"])
    visited = hex_to_argb(t["magenta"])

    qt6_colors = (
        "[ColorScheme]\n"
        f"active_colors={fg}, {btn}, {light}, {light}, {dark}, {mid}, {fg}, {fg}, {fg}, {dark}, {window}, {shadow}, {accent}, {on_accent}, {link}, {visited}, {window}, {fg}, {btn}, {fg}, #80{t['fg'].lstrip('#')}\n"
        f"disabled_colors={muted}, {btn}, {light}, {light}, {dark}, {mid}, {muted}, {fg}, {muted}, {dark}, {window}, {shadow}, {light}, {muted}, {link}, {visited}, {window}, {fg}, {btn}, {fg}, #80{t['muted'].lstrip('#')}\n"
        f"inactive_colors={fg}, {btn}, {light}, {light}, {dark}, {mid}, {fg}, {fg}, {fg}, {dark}, {window}, {shadow}, {accent_alt}, {fg}, {link}, {visited}, {window}, {fg}, {btn}, {fg}, #80{t['fg'].lstrip('#')}\n"
    )
    write_text(os.path.join(HOME, ".config/qt6ct/colors/caelus.conf"), qt6_colors)

    rgb_fg = hex_to_rgb(t["fg"])
    rgb_muted = hex_to_rgb(t["muted"])
    rgb_bg = hex_to_rgb(t["bg"])
    rgb_deep = hex_to_rgb(t["bg_deep"])
    rgb_surface = hex_to_rgb(t["surface"])
    rgb_elevated = hex_to_rgb(t["elevated"])
    rgb_accent = hex_to_rgb(t["accent"])
    rgb_bright = hex_to_rgb(t["accent_bright"])
    rgb_alt = hex_to_rgb(t["accent_alt"])
    rgb_on = hex_to_rgb(t["on_accent"])
    rgb_link = hex_to_rgb(t["blue"])
    rgb_green = hex_to_rgb(t["green"])
    rgb_red = hex_to_rgb(t["red"])
    rgb_vis = hex_to_rgb(t["magenta"])

    def color_block(section: str, bg_norm: str, bg_alt: str, fg_norm: str = rgb_fg) -> str:
        return (
            f"[{section}]\n"
            f"BackgroundAlternate={bg_alt}\n"
            f"BackgroundNormal={bg_norm}\n"
            f"DecorationFocus={rgb_accent}\n"
            f"DecorationHover={rgb_accent}\n"
            f"ForegroundActive={rgb_accent}\n"
            f"ForegroundInactive={rgb_muted}\n"
            f"ForegroundLink={rgb_link}\n"
            f"ForegroundNegative={rgb_red}\n"
            f"ForegroundNeutral={rgb_accent}\n"
            f"ForegroundNormal={fg_norm}\n"
            f"ForegroundPositive={rgb_green}\n"
            f"ForegroundVisited={rgb_vis}\n\n"
        )

    kde_palette = (
        "[ColorEffects:Disabled]\n"
        "Color=56,56,56\nColorAmount=0\nColorEffect=0\n"
        "ContrastAmount=0.65\nContrastEffect=1\nIntensityAmount=0.1\nIntensityEffect=2\n\n"
        "[ColorEffects:Inactive]\n"
        "ChangeSelectionColor=true\nColor=112,111,110\nColorAmount=0.025\nColorEffect=2\n"
        "ContrastAmount=0.1\nContrastEffect=2\nEnable=false\nIntensityAmount=0\nIntensityEffect=0\n\n"
        + color_block("Colors:Button", rgb_elevated, rgb_alt)
        + color_block("Colors:Complementary", rgb_surface, rgb_alt)
        + color_block("Colors:Header", rgb_elevated, rgb_surface)
        + color_block("Colors:Header][Inactive", rgb_surface, rgb_elevated)
        + color_block("Colors:Selection", rgb_accent, rgb_alt, rgb_on)
        + color_block("Colors:Tooltip", rgb_elevated, rgb_surface)
        + color_block("Colors:View", rgb_bg, rgb_surface)
        + color_block("Colors:Window", rgb_surface, rgb_elevated)
    )

    color_scheme_file = (
        kde_palette
        + f"[General]\nColorScheme=CaelusDark\nName={t['name']}\nshadeSortColumn=true\n\n"
        + "[KDE]\ncontrast=4\n\n"
        + f"[WM]\nactiveBackground={rgb_bg}\nactiveBlend={rgb_fg}\nactiveForeground={rgb_fg}\n"
        + f"inactiveBackground={rgb_surface}\ninactiveBlend={rgb_muted}\ninactiveForeground={rgb_muted}\n"
    )
    write_text(os.path.join(HOME, ".local/share/color-schemes/CaelusDark.colors"), color_scheme_file)

    kdeglobals = (
        kde_palette
        + "[General]\nColorScheme=CaelusDark\nshadeSortColumn=true\n\n"
        + "[UiSettings]\nColorScheme=CaelusDark\n\n"
        + "[Icons]\nTheme=breeze-dark\n\n"
        + "[KDE]\nAnimationDurationFactor=0.25\ncontrast=4\nwidgetStyle=qt6ct-style\n"
    )
    write_text(os.path.join(HOME, ".config/kdeglobals"), kdeglobals)
    set_ini_value(os.path.join(HOME, ".config/dolphinrc"), "UiSettings", "ColorScheme", "CaelusDark")


def find_mozilla_profiles(base_dirs: list[str]) -> list[str]:
    """Find active/existing profile directories under Mozilla-style config roots."""
    found: list[str] = []
    for base in base_dirs:
        if not os.path.isdir(base):
            continue
        installs_ini = os.path.join(base, "installs.ini")
        if os.path.isfile(installs_ini):
            with open(installs_ini, encoding="utf-8", errors="ignore") as f:
                for line in f:
                    if line.startswith("Default="):
                        rel = line.split("=", 1)[1].strip()
                        p = rel if os.path.isabs(rel) else os.path.join(base, rel)
                        if os.path.isdir(p) and p not in found:
                            found.append(p)
        profiles_ini = os.path.join(base, "profiles.ini")
        if os.path.isfile(profiles_ini):
            with open(profiles_ini, encoding="utf-8", errors="ignore") as f:
                for line in f:
                    if line.startswith("Path="):
                        rel = line.split("=", 1)[1].strip()
                        p = rel if os.path.isabs(rel) else os.path.join(base, rel)
                        if os.path.isdir(p) and p not in found:
                            found.append(p)
    return found


def update_browsers(t: dict) -> None:
    # LibreWolf (supports both XDG ~/.config/librewolf/librewolf and legacy ~/.librewolf)
    lw_profiles = find_mozilla_profiles(
        [
            os.path.join(HOME, ".config/librewolf/librewolf"),
            os.path.join(HOME, ".librewolf"),
        ]
    )
    for lw_profile in lw_profiles:
        lw_chrome_dir = os.path.join(lw_profile, "chrome")
        os.makedirs(lw_chrome_dir, exist_ok=True)
        uc_path = os.path.join(lw_chrome_dir, "userChrome.css")
        if os.path.exists(uc_path):
            with open(uc_path, encoding="utf-8") as f:
                uc = f.read()
            var_block = (
                ":root {\n"
                f"  --caelus-bg-deep: {t['bg_deep']};\n"
                f"  --caelus-bg: {t['bg']};\n"
                f"  --caelus-surface: {t['surface']};\n"
                f"  --caelus-elevated: {t['elevated']};\n"
                f"  --caelus-border: {t['border']};\n"
                f"  --caelus-fg: {t['fg']};\n"
                f"  --caelus-fg-muted: {t['muted']};\n"
                f"  --caelus-orange: {t['accent']};\n"
                f"  --caelus-orange-bright: {t['accent_bright']};"
            )
            uc = re.sub(
                r":root \{\n(?:  --caelus-[^\n]+\n)+",
                var_block + "\n",
                uc,
                count=1,
            )
            write_text(uc_path, uc)

        ucontent = f"""/* {t['name']} theme for LibreWolf internal pages */
@-moz-document url-prefix("about:") {{
  :root {{
    --in-content-page-background: {t['bg']} !important;
    --in-content-page-color: {t['fg']} !important;
    --in-content-box-background: {t['surface']} !important;
    --in-content-box-background-odd: {t['surface']} !important;
    --in-content-box-border-color: {t['border']} !important;
    --in-content-button-background: {t['elevated']} !important;
    --in-content-button-background-hover: {t['border']} !important;
    --in-content-primary-button-background: {t['accent']} !important;
    --in-content-primary-button-background-hover: {t['accent_bright']} !important;
    --in-content-primary-button-text-color: {t['on_accent']} !important;
    --in-content-link-color: {t['accent']} !important;
    --in-content-link-color-hover: {t['accent_bright']} !important;
    --in-content-accent-color: {t['accent']} !important;
    --in-content-focus-outline-color: {t['accent']} !important;
    --newtab-background-color: {t['bg']} !important;
    --newtab-background-color-secondary: {t['surface']} !important;
    --newtab-text-primary-color: {t['fg']} !important;
    --newtab-primary-action-background: {t['accent']} !important;
  }}

  body {{
    background-color: {t['bg']} !important;
    color: {t['fg']} !important;
    font-family: "B612", sans-serif !important;
  }}
}}
"""
        write_text(os.path.join(lw_chrome_dir, "userContent.css"), ucontent)

    # Zen Browser
    zen_profiles = find_mozilla_profiles(
        [
            os.path.join(HOME, ".config/zen"),
            os.path.join(HOME, ".zen"),
        ]
    )
    for zen_profile in zen_profiles:
        zen_user_js = (
            'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);\n'
            'user_pref("browser.theme.toolbar-theme", 0);\n'
            'user_pref("browser.theme.content-theme", 0);\n'
            'user_pref("browser.in-content.dark-mode", true);\n'
            'user_pref("ui.systemUsesDarkTheme", 1);\n'
            'user_pref("layout.css.prefers-color-scheme.content-override", 0);\n'
            'user_pref("zen.view.window.scheme", 0);\n'
            f'user_pref("zen.theme.accent-color", "{t["accent"]}");\n'
        )
        write_text(os.path.join(zen_profile, "user.js"), zen_user_js)

        zen_chrome = f"""/* {t['name']} color theme for Zen Browser */
:root {{
  color-scheme: dark !important;
  --zen-primary-color: {t['accent']} !important;
  --zen-colors-primary: {t['bg']} !important;
  --zen-colors-secondary: {t['surface']} !important;
  --zen-colors-tertiary: {t['bg_deep']} !important;
  --zen-colors-border: {t['border']} !important;
  --zen-colors-input-bg: {t['surface']} !important;
  --zen-colors-hover-bg: {t['elevated']} !important;
  --zen-appcontent-border: 1px solid {t['border']} !important;
  --lwt-accent-color: {t['bg_deep']} !important;
  --lwt-text-color: {t['fg']} !important;
  --toolbar-bgcolor: {t['bg_deep']} !important;
  --toolbar-color: {t['fg']} !important;
  --toolbar-text-color: {t['fg']} !important;
  --toolbar-field-background-color: {t['bg']} !important;
  --toolbar-field-color: {t['fg']} !important;
  --toolbar-field-text-color: {t['fg']} !important;
  --toolbar-field-border-color: {t['border']} !important;
  --toolbar-field-focus-background-color: {t['bg_deep']} !important;
  --toolbar-field-background-color-focus: {t['bg_deep']} !important;
  --toolbar-field-focus-color: {t['fg']} !important;
  --toolbar-field-text-color-focus: {t['fg']} !important;
  --lwt-toolbar-field-highlight: {t['accent']} !important;
  --lwt-toolbar-field-highlight-text: {t['on_accent']} !important;
  --focus-outline-color: {t['accent']} !important;
  --toolbarbutton-icon-fill: {t['fg']} !important;
  --toolbarbutton-hover-background: {t['elevated']} !important;
  --arrowpanel-background: {t['surface']} !important;
  --arrowpanel-color: {t['fg']} !important;
  --arrowpanel-border-color: {t['border']} !important;
  --sidebar-background-color: {t['bg']} !important;
  --sidebar-text-color: {t['fg']} !important;
  --sidebar-border-color: {t['border']} !important;
  --lwt-sidebar-background-color: {t['bg']} !important;
  --lwt-sidebar-text-color: {t['fg']} !important;
  --lwt-sidebar-highlight-background-color: {t['elevated']} !important;
  --lwt-sidebar-highlight-text-color: {t['accent']} !important;
  --background-color-box: {t['surface']} !important;
  --background-color-canvas: {t['bg']} !important;
  --text-color: {t['fg']} !important;
  --text-color-deemphasized: {t['muted']} !important;
  --input-bgcolor: {t['surface']} !important;
  --input-color: {t['fg']} !important;
  --input-border-color: {t['border']} !important;
  --button-bgcolor: {t['elevated']} !important;
  --button-hover-bgcolor: {t['border']} !important;
  --button-color: {t['fg']} !important;
  --menu-background-color: {t['surface']} !important;
  --menu-color: {t['fg']} !important;
  --menu-border-color: {t['border']} !important;
  --menuitem-hover-background-color: {t['elevated']} !important;
}}

#sidebar-box,
#sidebar-header,
#sidebar,
#sidebar-panel-header,
.sidebar-panel,
#bookmarksPanel,
#history-panel,
#places,
#placesToolbar,
#placesList,
#placeContent,
tree.sidebar-placesTree {{
  background-color: {t['bg']} !important;
  color: {t['fg']} !important;
  color-scheme: dark !important;
}}

#sidebar-box,
#sidebar-header {{
  border-color: {t['border']} !important;
}}

.sidebar-panel #search-box,
#sidebar-search-container input,
#sidebar-search-container moz-input-search,
search-textbox {{
  background-color: {t['surface']} !important;
  color: {t['fg']} !important;
  border: 1px solid {t['border']} !important;
}}

.sidebar-placesTreechildren::-moz-tree-row(selected),
.sidebar-placesTreechildren::-moz-tree-row(selected, focus) {{
  background-color: {t['elevated']} !important;
}}

.sidebar-placesTreechildren::-moz-tree-cell-text(selected),
.sidebar-placesTreechildren::-moz-tree-cell-text(selected, focus) {{
  color: {t['accent']} !important;
}}

menupopup,
panel {{
  --panel-background: {t['surface']} !important;
  --panel-color: {t['fg']} !important;
  --panel-border-color: {t['border']} !important;
}}

#urlbar,
#urlbar[breakout-extend],
#urlbar[open],
#urlbar-input {{
  --toolbar-field-text-color: {t['fg']} !important;
  --toolbar-field-text-color-focus: {t['fg']} !important;
  color: {t['fg']} !important;
}}

#urlbar-input::placeholder {{
  color: {t['muted']} !important;
  opacity: 1 !important;
}}

#urlbar[focused="true"] > #urlbar-background {{
  border-color: {t['accent']} !important;
}}

.tabbrowser-tab[selected="true"] .tab-background {{
  border: 1px solid {t['accent']} !important;
}}
"""
        write_text(os.path.join(zen_profile, "chrome/userChrome.css"), zen_chrome)

        zen_ucontent = f"""/* {t['name']} theme for Zen internal pages */
@-moz-document url-prefix("about:"), url-prefix("chrome://browser/"), url-prefix("chrome://global/") {{
  :root {{
    color-scheme: dark !important;
    --in-content-page-background: {t['bg']} !important;
    --in-content-page-color: {t['fg']} !important;
    --in-content-box-background: {t['surface']} !important;
    --in-content-box-background-odd: {t['surface']} !important;
    --in-content-box-border-color: {t['border']} !important;
    --in-content-button-background: {t['elevated']} !important;
    --in-content-button-background-hover: {t['border']} !important;
    --in-content-primary-button-background: {t['accent']} !important;
    --in-content-primary-button-background-hover: {t['accent_bright']} !important;
    --in-content-primary-button-text-color: {t['on_accent']} !important;
    --in-content-link-color: {t['accent']} !important;
    --in-content-link-color-hover: {t['accent_bright']} !important;
    --in-content-accent-color: {t['accent']} !important;
    --in-content-focus-outline-color: {t['accent']} !important;
    --sidebar-background-color: {t['bg']} !important;
    --sidebar-text-color: {t['fg']} !important;
    --sidebar-border-color: {t['border']} !important;
    --zen-about-primary-background: {t['bg']} !important;
    --zen-about-primary-color: {t['accent']} !important;
    --zen-about-text-color: {t['fg']} !important;
    --zen-about-link-color: {t['accent']} !important;
  }}

  .sidebar-panel,
  #bookmarksPanel,
  #history-panel {{
    background-color: {t['bg']} !important;
    color: {t['fg']} !important;
    color-scheme: dark !important;
  }}

  .sidebar-panel #search-box,
  #sidebar-search-container input,
  search-textbox {{
    background-color: {t['surface']} !important;
    color: {t['fg']} !important;
    border: 1px solid {t['border']} !important;
  }}
}}
"""
        write_text(os.path.join(zen_profile, "chrome/userContent.css"), zen_ucontent)


def apply_theme(t: dict, reload_live: bool = True) -> None:
    write_text(STATE_FILE, json.dumps(t, indent=2) + "\n")
    write_text(os.path.join(HOME, ".local/state/nvim/active_colorscheme"), "caelus\n")

    update_sway_visuals(t)
    update_palette_conf(t)
    update_foot(t)
    update_yazi(t)
    update_gtk(t)
    update_qt_and_kde(t)
    update_browsers(t)

    if reload_live:
        subprocess.run(["swaymsg", "reload"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(
            ["swaymsg", "-t", "send_tick", "zenith-status-refresh"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        subprocess.run(["pkill", "-USR1", "-x", "nvim"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        subprocess.run(["pkill", "-USR1", "-f", "/\\.config/sway/status\\.py$"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def cmd_list(names_only: bool = False) -> None:
    active = read_active_id()
    for tid in THEME_ORDER:
        t = THEMES[tid]
        suffix = " [active]" if tid == active else ""
        if names_only:
            print(f"{t['name']}{suffix}")
        else:
            print(f"{tid}\t{t['name']}{suffix}")


def cmd_preview(raw_item: str) -> None:
    tid = raw_item.split("\t", 1)[0]
    t = resolve_theme(tid)
    if not t:
        return

    active_id = read_active_id()
    is_active = t["id"] == active_id

    swatches = [
        ("Accent", t["accent"]),
        ("Bright", t["accent_bright"]),
        ("Alt", t["accent_alt"]),
        ("Deep BG", t["bg_deep"]),
        ("Surface", t["surface"]),
        ("Border", t["border"]),
        ("Text", t["fg"]),
        ("Green", t["green"]),
        ("Blue", t["blue"]),
        ("Magenta", t["magenta"]),
        ("Cyan", t["cyan"]),
        ("Red", t["red"]),
        ("Yellow", t["yellow"]),
        ("Muted", t["muted"]),
    ]

    width, height = 920, 224
    cols = 7
    pad_x = 24
    gap_x = 14
    card_w = (width - 2 * pad_x - (cols - 1) * gap_x) // cols
    swatch_h = 34
    font = "B612 Mono, JetBrainsMono Nerd Font, monospace"

    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}">',
        f'  <rect x="1" y="1" width="{width - 2}" height="{height - 2}" rx="10" fill="{t["bg"]}" stroke="{t["border"]}" stroke-width="2"/>',
        f'  <text x="{pad_x}" y="34" fill="{t["accent"]}" font-family="{font}" font-size="20" font-weight="bold">{html.escape(t["name"])}</text>',
        f'  <text x="{width - pad_x}" y="33" text-anchor="end" fill="{t["muted"]}" font-family="{font}" font-size="14">{html.escape(t["id"])}</text>',
    ]

    if is_active:
        parts.append(f'  <rect x="{pad_x}" y="44" width="68" height="20" rx="4" fill="{t["accent"]}"/>')
        parts.append(f'  <text x="{pad_x + 34}" y="58" text-anchor="middle" fill="{t["on_accent"]}" font-family="{font}" font-size="11" font-weight="bold">ACTIVE</text>')
    else:
        parts.append(f'  <line x1="{pad_x}" y1="50" x2="{width - pad_x}" y2="50" stroke="{t["border"]}" stroke-width="1"/>')

    for idx, (label, color) in enumerate(swatches):
        row = idx // cols
        col = idx % cols
        x = pad_x + col * (card_w + gap_x)
        y = 74 + row * 72
        parts.append(
            f'  <rect x="{x}" y="{y}" width="{card_w}" height="{swatch_h}" rx="6" fill="{color}" stroke="{t["border"]}" stroke-width="1"/>'
        )
        parts.append(
            f'  <text x="{x + 2}" y="{y + swatch_h + 15}" fill="{t["fg"]}" font-family="{font}" font-size="12">{html.escape(label)}</text>'
        )
        parts.append(
            f'  <text x="{x + 2}" y="{y + swatch_h + 29}" fill="{t["muted"]}" font-family="{font}" font-size="11">{html.escape(color)}</text>'
        )

    parts.append("</svg>")
    sys.stdout.write("\n".join(parts))


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(1)

    cmd = sys.argv[1]
    if cmd == "list":
        cmd_list(names_only="--names" in sys.argv)
    elif cmd == "preview":
        item = sys.argv[2] if len(sys.argv) > 2 else os.environ.get("FSEL_PREVIEW_ITEM", "")
        cmd_preview(item)
    elif cmd == "apply":
        if len(sys.argv) < 3:
            sys.exit(1)
        raw = sys.argv[2].split("\t", 1)[0]
        t = resolve_theme(raw)
        if not t:
            sys.exit(1)
        reload_live = "--no-reload" not in sys.argv
        apply_theme(t, reload_live=reload_live)
    else:
        sys.exit(1)


if __name__ == "__main__":
    main()
