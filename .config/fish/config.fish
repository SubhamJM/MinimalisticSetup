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
