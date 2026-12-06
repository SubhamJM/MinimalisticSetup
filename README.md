# MinimalisticSetup

A dark, keyboard-driven **Sway** dotfiles setup for Arch / CachyOS Linux—originally built around ***dacctal***'s `caelus` theme (`daccfiles`) and customized into a complete laptop-ready desktop with dwindle auto-tiling, an interactive `swaybar`, a single-instance Rust/GPUI `zenith-shell` launcher/clipboard/theme/wallpaper/power suite, `awww` wallpapers, `fish` + `zoxide`, Neovim, Yazi, and system-wide GTK/Qt6/browser theming.

---

## Software Stack

| Category | Choice | Purpose |
| :--- | :--- | :--- |
| **Window Manager** | `sway` + `autotiling` | Wayland tiling WM with Hyprland-style dwindle auto-splitting |
| **Status Bar** | `swaybar` + [status.py](.config/sway/status.py) | Lightweight bar with date/time and clickable volume, battery, BT, Wi-Fi/Ethernet, and hotspot modules |
| **Wallpaper Daemon** | `awww` (`awww-daemon`) | Lightweight Wayland wallpaper daemon with persistent caching and smooth transitions |
| **Terminal & Shell** | `foot` + `fish` + `zoxide` | Primary terminal (`foot`), `fish` shell (greeting disabled), smart directory jumping (`z` / `zi`), `eza`, `btop`, `fastfetch` |
| **App Launcher** | `zenith-shell` (`--apps`) | Native GPUI centered launcher with app icons, subsequence search, `=` calculator (`qalc`), and `?` web search ([launch-apps.sh](.config/sway/launch-apps.sh)) |
| **Clipboard Manager** | `zenith-shell` (`--clipboard`) + `cliphist` + `wl-clipboard` | Split text & image clipboard history with live preview and `Copy` button ([launch-clipboard.sh](.config/sway/launch-clipboard.sh)) |
| **Theme Switcher** | `zenith-shell` + [themes.py](.config/sway/themes.py) | 6-theme switcher with live reload across Sway, `zenith-shell`, terminals, Neovim, Yazi, GTK, Qt6, and browsers |
| **Wallpaper Switcher** | `zenith-shell` (`--wallpapers`) + `awww` ([launch-wallpaper.sh](.config/sway/launch-wallpaper.sh)) | Interactive picker for `~/Wallpapers` with native GPUI image preview |
| **Power Menu** | `zenith-shell` (`-p Power`) ([powermenu.sh](.config/sway/powermenu.sh)) | Floating shutdown / reboot / suspend / hibernate / logout menu |
| **Web Browser** | `zen-browser` (default) | Default system & Sway browser (`$BROWSER=zen-browser`, `zen.desktop`), with LibreWolf dark/CSS support included |
| **File Managers** | `yazi` (TUI) + `dolphin` (GUI) | Terminal file manager (`y`) and Qt6 GUI file manager themed via `qt6ct` + `Breeze` |
| **Editor** | `neovim` | `vim.pack` setup with `alpha-nvim`, `neo-tree`, `telescope`, `lualine`, `bufferline`, `blink.cmp`, `which-key`, LSP, Treesitter, and full dynamic theme sync via `current-theme.json` + `SIGUSR1` |
| **System GUIs** | `pavucontrol`, `blueman-manager`, `kcmshell6` (`plasma-nm`) | Floating audio mixer, Bluetooth manager, and Wi-Fi connection UI triggered from `swaybar` |
| **Screenshots & Brightness** | `grim` + `slurp` + `brightnessctl` + `libpulse` (`pactl`) | Region/full screenshots to clipboard, hardware brightness & volume keys |
| **Fonts & Cursor** | `B612 Mono`, `JetBrainsMono Nerd Font`, `RobotoMono Nerd Font`, `Bibata-Original-Ice` | Consistent cockpit-inspired mono font, Nerd Font bar icons, and `25px` cursor |

---

## Keybinds (`$mod` = `Super` / Windows Key)

### Basics & Launchers
| Keybind | Action |
| :--- | :--- |
| `Super + Enter` | Open terminal (`foot` running `fish`) |
| `Super + Space` | Open `zenith-shell` app launcher |
| `Super + v` | Open `zenith-shell` clipboard history (text & images) |
| `Super + t` | Open `zenith-shell` theme switcher |
| `Super + w` | Open `zenith-shell` wallpaper switcher (`~/Wallpapers`) |
| `Super + p` | Open `zenith-shell` power menu |
| `Super + b` | Open Zen Browser |
| `Super + e` | Open Yazi file manager (`foot yazi`) |
| `Super + q` | Close focused window |
| `Super + Shift + r` | Reload Sway configuration |
| `Super + Shift + e` | Exit Sway |

### Navigation & Window Movement (Vim-style)
| Keybind | Action |
| :--- | :--- |
| `Super + h / j / k / l` | Move focus left / down / up / right |
| `Super + Shift + h / j / k / l` | Move focused window left / down / up / right |

### Workspaces & Trackpad Gestures
| Keybind / Gesture | Action |
| :--- | :--- |
| `Super + 1` .. `0` | Switch to workspace `1`–`10` |
| `Super + n` / `Super + m` | Switch to workspace `11` / `12` |
| `Super + Shift + 1` .. `0`, `n`, `m` | Move focused window to workspace `1`–`12` **and follow focus there** |
| **3-finger swipe up / down** | Switch to next / previous workspace |

### Layouts, Maximize & Floating
| Keybind / Mouse | Action |
| :--- | :--- |
| `Super + f` | Toggle **Maximize** (fills workspace below `swaybar`, keeps bar & border visible) |
| `Super + Shift + f` | Toggle **Fullscreen** (covers entire screen, hides `swaybar`) |
| `Super + ~` (`Super + grave` / `asciitilde`) | Toggle floating vs. tiling for focused window |
| `Super + Left-Click drag` | Move floating window |
| `Super + Right-Click drag` | Resize floating window |
| `Super + g` / `Super + c` | Horizontal split (`splith`) / Vertical split (`splitv`) |
| `Super + s` | Stacking layout |

*(All `zenith-shell` menus—`Super + Space`, `Super + v`, `Super + t`, `Super + w`, and `Super + p`—connect to the warm `zenith-shell daemon` started in [exec](.config/sway/exec) so repeated presses focus the existing popup and opening a different menu closes the previous one. Theme, Wallpaper, Clipboard, and Power menus open in Vim navigation mode: `j`/`k`/`h`/`l`/`g`/`G` to navigate, `/` to search, `Esc` to return to navigation or close, and `q` to close; the App Launcher opens directly in search mode.)*

### Media, Brightness & Screenshots
| Key | Action |
| :--- | :--- |
| `Print` | Screenshot selected area to clipboard (`grim` + `slurp`) |
| `Shift + Print` | Screenshot entire screen to clipboard |
| Volume / Mute keys | Adjust volume ±5% or toggle mute (instantly refreshes `swaybar`) |
| Brightness keys | Adjust screen brightness ±5% (`brightnessctl`) |

---

## Interactive `swaybar` Modules (Top-Right)

Ordered left-to-right: **Date & Time** → **Volume** → **Battery** → **Bluetooth** → **Ethernet / Wi-Fi** → **Hotspot**

* **Date & Time**: Displays minimalistic day, date, and 12-hour `HH:MM` clock (`Sun, Dec 06 · 06:02 PM`).
* **Volume**: Left-click opens `pavucontrol` (floating); right/middle-click toggles mute; scroll up/down adjusts volume ±5%.
* **Battery**: Displays percentage and charging status from `/sys/class/power_supply/BAT*` (turns urgent red at `<= 15%`).
* **Bluetooth**: Shows powered state; left-click opens `blueman-manager` (floating).
* **Ethernet / Wi-Fi**: Prioritizes showing **Ethernet** whenever wired Ethernet is connected, otherwise shows connected Wi-Fi SSID / status; left-click opens Plasma's Wi-Fi settings (`kcmshell6 kcm_mobile_wifi`, floating).
* **Hotspot**: Left-click toggles your NetworkManager hotspot on/off (automatically creates a default `Hotspot` profile via `nmcli device wifi hotspot` if none exists yet, and highlights with the active theme accent when `ON`).

---

## Dynamic Theme Switcher (`Super + t`)

Press **`Super + t`** to switch between 6 built-in themes. All themes keep Caelus's neutral dark-grey base (`#0f0f0f` / `#141514` / `#1e1f1e` / `#3b403c`) while changing accent and syntax/UI colors across Sway, `swaybar`, `zenith-shell`, `foot`, `fzf`, `yazi`, `neovim`, GTK3/GTK4, Qt6/Dolphin, Zen Browser, and LibreWolf:

1. `Caelus Orange (Default)` (`#ef934d`)
2. `Sky Blue` (`#5cc4f5`)
3. `Light Purple` (`#c69eff`)
4. `Crimson Maroon` (`#d93b55`)
5. `Monochrome (Black & White)` (`#ededed`)
6. `Light Green` (`#82e39a`)

---

## Touchpad, Keyboard & Display Defaults

* **Touchpad** ([.config/sway/config](.config/sway/config)): `natural_scroll enabled`, `tap enabled` (1-finger tap = left click, 2-finger tap = right click), `drag enabled` (tap-and-hold drag).
* **Keyboard** ([.config/sway/config](.config/sway/config)): `repeat_delay 250`, `repeat_rate 45`.
* **Display** ([.config/sway/monitors](.config/sway/monitors)): `output eDP-1 scale 1.2`.
* **Shell helpers** ([.config/fish/config.fish](.config/fish/config.fish)): `nv` (`nvim`), `ls` (`eza --icons=always`), `ff` (`fastfetch`), `scsh` (region screenshot), `y` (`yazi` cd-on-exit wrapper), `z` / `zi` (`zoxide`).

---

## Installation (Arch / CachyOS Linux)

```bash
git clone https://github.com/SubhamJM/MinimalisticSetup.git ~/git/MinimalisticSetup
cd ~/git/MinimalisticSetup
./install.sh
```

`./install.sh` automatically:
1. Installs all required `pacman` packages (including `awww` and `libqalculate`), `AUR` packages (`yay`), and builds/installs `zenith-shell` to `~/.local/bin/zenith-shell`.
2. Backs up any conflicting configs/directories and symlinks `.config/{sway,foot,fish,fastfetch,btop,yazi,nvim}`, `.themes/caelus`, and `Wallpapers` (`~/Wallpapers`).
3. Configures `environment.d`, dark GTK3/GTK4 + `gsettings`, `qt6ct`, default browser (`zen.desktop`), and applies the `caelus` theme across all apps.

### Post-Install Notes
* **Monitors**: Check [.config/sway/monitors](.config/sway/monitors) if your internal display isn't `eDP-1` (`swaymsg -t get_outputs`).
* **Services**: On a fresh Arch install, enable `sudo systemctl enable --now NetworkManager bluetooth`.
* **Login shell**: `foot` already launches `fish` directly; run `chsh -s /usr/bin/fish` if you also want `fish` on TTY/SSH logins.
* **Neovim**: Open `nvim` once so `vim.pack` installs plugins.
* **GTK and Dolphin colors**: The theme switcher writes GTK3/GTK4 settings, `gsettings`, KDE colors, and `qt6ct.conf` on every apply. Log out and back in after installation so `QT_QPA_PLATFORMTHEME=qt6ct` reaches newly launched Qt apps. Close and reopen Dolphin and other open apps after switching themes to load their new palettes.

---

## Special Thanks
* **Mjoyufull**: https://github.com/Mjoyufull — [fsel](https://github.com/Mjoyufull/fsel.git) & launcher inspiration
* **kuokuo123**: https://github.com/kuokuo123 — `otter-launcher`
* **heather7283**: https://github.com/heather7283 — `pipemixer`
