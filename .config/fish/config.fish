if status is-interactive
  # commands to run in interactive sessions can go here
  set -g fish_greeting

  if string match -q '*sway*' "$XDG_CURRENT_DESKTOP"
    set -gx QT_QPA_PLATFORMTHEME qt6ct
  end
  set -gx BROWSER zen-browser

  # aliases
  alias nv='nvim'
  alias ls='eza --icons=always'
  alias grep='grep --color=auto'
  alias scsh='grim -g "$(slurp)" - | wl-copy'
  alias ff='fastfetch'
  alias dark='sudo ddcutil setvcp 10 5 --display 2 & sudo ddcutil setvcp 10 5 --display 1;'
  alias bright='sudo ddcutil setvcp 10 100 --display 2 & sudo ddcutil setvcp 10 100 --display 1;'
  alias kys='exit'

  if command -q zoxide
    zoxide init fish | source
  end
end



# yazi
function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi --cwd-file="$tmp" $argv
    if test -s "$tmp"
        if test -n (cat -- "$tmp") -a (cat -- "$tmp") != (pwd)
            cd -- (cat -- "$tmp")
        end
    end
    rm -f -- "$tmp"
end

# Stop codex background daemon when exiting or Ctrl+C'ing out of codex
function codex --wraps codex --description "Run codex and clean up its background daemon on exit"
    sh -c '
        cleanup() {
            if ! ps -u "$(id -u)" -o args= | grep -E "^(/usr/bin/)?codex([[:space:]]|$)" | grep -vq "app-server"; then
                codex app-server daemon stop >/dev/null 2>&1 || true
                pkill -u "$(id -u)" -f "[c]odex app-server" >/dev/null 2>&1 || true
            fi
        }
        trap cleanup EXIT
        trap "exit 129" HUP
        trap "exit 143" TERM
        codex "$@"
    ' sh $argv
end

# Run opencode standalone by default and clean up any background server on exit/Ctrl+C
function opencode --wraps opencode --description "Run opencode standalone and clean up its server on exit"
    set -l use_standalone 1
    for arg in $argv
        switch $arg
            case '--standalone' '--server' '--server=*' '-h' '--help' '-v' '--version' \
                 'upgrade' 'update' 'uninstall' 'acp' 'api' 'debug' 'auth' 'mcp' \
                 'plugin' 'models' 'stats' 'mini' 'run' 'session' 'service' \
                 'reload' 'machine' 'pair' 'serve' 'help' 'completion'
                set use_standalone 0
                break
        end
    end

    if test $use_standalone -eq 1
        set argv --standalone $argv
    end

    sh -c '
        cleanup() {
            if ! ps -u "$(id -u)" -o args= | grep -E "^(/usr/bin/)?opencode([[:space:]]|$)" | grep -vq "serve"; then
                opencode service stop >/dev/null 2>&1 || true
                pkill -u "$(id -u)" -f "[o]pencode serve" >/dev/null 2>&1 || true
            fi
        }
        trap cleanup EXIT
        trap "exit 129" HUP
        trap "exit 143" TERM
        opencode "$@"
    ' sh $argv
end
