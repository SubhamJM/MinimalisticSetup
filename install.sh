#!/usr/bin/env bash
set -euo pipefail

# daccfiles installer for Arch / CachyOS Linux
# Installs all dependencies for the Sway + Caelus setup, deploys symlinks,
# configures GTK/Qt6/Dolphin dark theming, sets up Zen Browser, and applies
# the dynamic theme engine.

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/daccfiles_backup_$(date +%Y%m%d_%H%M%S)"
BACKUP_CREATED=0

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

info()  { printf "${BLUE}[INFO]${NC} %s\n" "$*"; }
ok()    { printf "${GREEN}[OK]${NC}   %s\n" "$*"; }
warn()  { printf "${YELLOW}[WARN]${NC} %s\n" "$*"; }
err()   { printf "${RED}[ERR]${NC}  %s\n" "$*" >&2; }

if [[ "${EUID}" -eq 0 ]]; then
  err "Do not run this script as root. Run as your normal user (sudo will be used when needed)."
  exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
  err "pacman not found. This install script is written for Arch / CachyOS Linux."
  exit 1
fi

# ------------------------------------------------------------------------------
# 1. Dependency definitions
# ------------------------------------------------------------------------------
PACMAN_PACKAGES=(
  # Window manager & Wayland session
  sway
  autotiling
  xdg-desktop-portal-wlr
  xdg-desktop-portal-gtk
  grim
  slurp
  wl-clipboard
  cliphist
  brightnessctl
  wlsunset
  mako
  libpulse
  pavucontrol
  syncthing
  qt6ct
  breeze
  breeze-icons
  kcmutils
  plasma-nm
  blueman
  bluez
  bluez-utils
  networkmanager

  # Terminal, shell & CLI tools
  foot
  fish
  eza
  fastfetch
  btop
  yazi
  neovim
  fzf
  zoxide
  ddcutil
  glib2
  libqalculate
  python

  # Neovim tooling & build essentials
  git
  ripgrep
  fd
  unzip
  base-devel
  nodejs
  npm
  python-pylint

  # Fonts
  ttf-terminus-nerd
  ttf-roboto-mono-nerd
  ttf-jetbrains-mono-nerd
)

AUR_PACKAGES=(
  ttf-b612
)

# Check repos vs AUR for packages that exist in CachyOS repos but AUR on vanilla Arch
if pacman -Si bibata-cursor-theme >/dev/null 2>&1; then
  PACMAN_PACKAGES+=(bibata-cursor-theme)
else
  AUR_PACKAGES+=(bibata-cursor-theme-bin)
fi

if pacman -Si zen-browser-bin >/dev/null 2>&1; then
  PACMAN_PACKAGES+=(zen-browser-bin)
else
  AUR_PACKAGES+=(zen-browser-bin)
fi

if pacman -Si awww >/dev/null 2>&1; then
  PACMAN_PACKAGES+=(awww)
else
  AUR_PACKAGES+=(awww)
fi

# ------------------------------------------------------------------------------
# 2. Helper functions
# ------------------------------------------------------------------------------
ensure_yay() {
  if command -v yay >/dev/null 2>&1; then
    ok "AUR helper found: yay"
    return 0
  fi

  warn "yay not found. Bootstrapping yay from AUR..."
  sudo pacman -S --needed --noconfirm git base-devel
  local tmpdir
  tmpdir="$(mktemp -d)"
  git clone https://aur.archlinux.org/yay.git "$tmpdir/yay"
  (cd "$tmpdir/yay" && makepkg -si --noconfirm)
  rm -rf "$tmpdir"
  ok "yay installed"
}

check_and_install_pacman() {
  local missing=()
  info "Checking official repository packages..."
  for pkg in "${PACMAN_PACKAGES[@]}"; do
    if pacman -Qi "$pkg" >/dev/null 2>&1; then
      printf "  [installed] %s\n" "$pkg"
    else
      printf "  [missing]   %s\n" "$pkg"
      missing+=("$pkg")
    fi
  done

  if ((${#missing[@]} > 0)); then
    info "Installing missing official packages (${#missing[@]})..."
    sudo pacman -S --needed "${missing[@]}"
    ok "Official packages installed"
  else
    ok "All official packages are already installed"
  fi
}

check_and_install_aur() {
  local missing=()
  info "Checking AUR packages..."
  for pkg in "${AUR_PACKAGES[@]}"; do
    if pacman -Qi "$pkg" >/dev/null 2>&1; then
      printf "  [installed] %s\n" "$pkg"
    else
      printf "  [missing]   %s\n" "$pkg"
      missing+=("$pkg")
    fi
  done

  if ((${#missing[@]} > 0)); then
    ensure_yay
    info "Installing missing AUR packages (${#missing[@]})..."
    yay -S --needed "${missing[@]}"
    ok "AUR packages installed"
  else
    ok "All AUR packages are already installed"
  fi
}

check_and_install_zenith() {
  if command -v zenith-shell >/dev/null 2>&1 || [[ -x "$HOME/.local/bin/zenith-shell" ]]; then
    ok "zenith-shell already installed"
    return 0
  fi

  local zenith_src="$HOME/git/swaydy/DynamicYou/sway/gpui-shell"
  if [[ -d "$zenith_src" ]]; then
    info "Building zenith-shell from $zenith_src..."
    if ! command -v cargo >/dev/null 2>&1; then
      info "Installing rust for cargo..."
      sudo pacman -S --needed rust
    fi
    (cd "$zenith_src" && cargo build --release --locked && mkdir -p "$HOME/.local/bin" && install -m 755 target/release/zenith-shell "$HOME/.local/bin/zenith-shell")
    ok "zenith-shell installed to $HOME/.local/bin/zenith-shell"
  else
    warn "zenith-shell not found at $HOME/.local/bin/zenith-shell and source dir $zenith_src does not exist."
  fi
}

backup_and_link() {
  local src="$1"
  local dst="$2"
  local parent
  parent="$(dirname "$dst")"
  mkdir -p "$parent"

  if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
    ok "Already linked: $dst -> $src"
    return 0
  fi

  if [[ -e "$dst" || -L "$dst" ]]; then
    if [[ "$BACKUP_CREATED" -eq 0 ]]; then
      mkdir -p "$BACKUP_DIR"
      BACKUP_CREATED=1
      info "Backing up existing configs to $BACKUP_DIR"
    fi
    local name
    name="$(basename "$dst")"
    if [[ -e "$BACKUP_DIR/$name" || -L "$BACKUP_DIR/$name" ]]; then
      name="${name}_$(date +%s)"
    fi
    mv "$dst" "$BACKUP_DIR/$name"
    warn "Backed up existing $dst -> $BACKUP_DIR/$name"
  fi

  ln -s "$src" "$dst"
  ok "Linked: $dst -> $src"
}

deploy_dotfiles() {
  info "Deploying daccfiles symlinks..."
  mkdir -p "$HOME/.config" "$HOME/.themes"

  local config_dirs=(
    sway
    foot
    fish
    fastfetch
    btop
    yazi
    nvim
  )

  for dir in "${config_dirs[@]}"; do
    backup_and_link "$REPO_DIR/.config/$dir" "$HOME/.config/$dir"
  done

  backup_and_link "$REPO_DIR/.themes/caelus" "$HOME/.themes/caelus"
  if [[ -d "$REPO_DIR/Wallpapers" ]]; then
    backup_and_link "$REPO_DIR/Wallpapers" "$HOME/Wallpapers"
  fi

  local sway_scripts=(
    status.py
    themes.py
    maximize.py
    zenith-menu.sh
    powermenu.sh
    launch-apps.sh
    launch-clipboard.sh
    launch-theme-switcher.sh
    launch-wallpaper.sh
  )
  for script in "${sway_scripts[@]}"; do
    if [[ -f "$REPO_DIR/.config/sway/$script" ]]; then
      chmod +x "$REPO_DIR/.config/sway/$script"
    fi
  done
  ok "Marked Sway helper scripts executable"
}

setup_environment_and_theming() {
  info "Configuring environment variables and default browser..."

  mkdir -p "$HOME/.config/environment.d"
  cat >"$HOME/.config/environment.d/90-sway-qt.conf" <<'EOF'
QT_QPA_PLATFORMTHEME=qt6ct
BROWSER=zen-browser
EOF

  if command -v xdg-settings >/dev/null 2>&1 && [[ -f /usr/share/applications/zen.desktop ]]; then
    xdg-settings set default-web-browser zen.desktop >/dev/null 2>&1 || true
    ok "Set default browser to zen.desktop"
  fi
}

setup_browsers() {
  info "Checking browser profiles for theme synchronization..."

  if command -v zen-browser >/dev/null 2>&1; then
    local zen_dir="$HOME/.config/zen"
    if [[ ! -f "$zen_dir/profiles.ini" ]]; then
      info "Initializing default Zen Browser profile..."
      zen-browser --headless -CreateProfile "Default (release)" >/dev/null 2>&1 || true
    fi
    if [[ -f "$zen_dir/profiles.ini" ]]; then
      ok "Zen Browser profile ready under $zen_dir"
    else
      warn "Launch Zen Browser once, then switch themes with Super+t (or themes.py apply) to apply browser colors."
    fi
  fi

  if command -v librewolf >/dev/null 2>&1; then
    local lw_dir="$HOME/.config/librewolf/librewolf"
    if [[ ! -f "$lw_dir/profiles.ini" && ! -f "$HOME/.librewolf/profiles.ini" ]]; then
      info "Initializing default LibreWolf profile..."
      librewolf --headless -CreateProfile "default-release" >/dev/null 2>&1 || true
    fi
  fi
}

apply_initial_theme() {
  local active_theme="caelus"
  if [[ -f "$HOME/.config/sway/current-theme.json" ]]; then
    active_theme="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("id","caelus"))' "$HOME/.config/sway/current-theme.json" 2>/dev/null || echo caelus)"
  fi
  info "Applying theme '$active_theme' across Sway, zenith-shell, foot, Yazi, Neovim, GTK, Qt6, and browsers..."
  python3 "$HOME/.config/sway/themes.py" apply "$active_theme" --no-reload
  ok "Theme '$active_theme' applied"
}

# ------------------------------------------------------------------------------
# 3. Run installation steps
# ------------------------------------------------------------------------------
printf "\n${BOLD}=== daccfiles Setup Installer ===${NC}\n"
info "Repository: $REPO_DIR"

check_and_install_pacman
check_and_install_aur
check_and_install_zenith
deploy_dotfiles
setup_environment_and_theming
setup_browsers
apply_initial_theme

printf "\n${BOLD}=== Setup Complete ===${NC}\n"
if [[ "$BACKUP_CREATED" -eq 1 ]]; then
  info "Previous configs were backed up to: $BACKUP_DIR"
fi

cat <<EOF

Next steps / manual notes:
  1. Monitors: Edit $REPO_DIR/.config/sway/monitors if your laptop display is
     not eDP-1 or if you want a different scale than 1.2.
  2. Default shell: foot already launches fish directly. Optionally run
     'chsh -s /usr/bin/fish' if you also want fish as your TTY/login shell.
  3. Services: Enable Bluetooth & NetworkManager on a fresh install if needed:
     'sudo systemctl enable --now NetworkManager bluetooth'
  4. Keybinds quick reference:
     - Super + Enter       : foot terminal (fish + zoxide)
     - Super + Space       : zenith-shell app launcher (+ calculator & web search)
     - Super + v           : zenith-shell clipboard manager (via cliphist)
     - Super + t           : zenith-shell theme switcher (6 themes)
     - Super + w           : zenith-shell wallpaper switcher (~/Wallpapers)
     - Super + p           : zenith-shell power menu
     - Super + b           : Zen Browser
     - Super + f / Shift+f : Maximize window / Fullscreen
     - Super + ~ / q       : Toggle floating / Close window
  5. Neovim plugins: Launch 'nvim' once to let vim.pack install plugins.
EOF
