# 10-env: paths, defaults, history, shell options

case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) PATH="$HOME/.local/bin:$PATH" ;; esac
case ":$PATH:" in *":$DOTFILES/bin:"*) ;; *) PATH="$DOTFILES/bin:$PATH" ;; esac
export PATH

export EDITOR=vim VISUAL=vim
export LESS='-R -F -i'

# bat: colours follow the terminal palette, so `theme` recolours code too
export BAT_THEME=ansi
if command -v bat >/dev/null; then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT=-c   # colourful man pages
fi
# delta (git diffs): on the console use plain red/green text instead of tinted backgrounds
[[ $DOT_DISPLAY == console ]] && export DELTA_FEATURES=+console

# History: big, timestamped, no duplicates, shared between terminals as you go
HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T  '
HISTIGNORE='ls:l:ll:la:cd:cd -:pwd:exit:clear:history'
shopt -s histappend cmdhist

# autocd: type a folder name to enter it; cdspell/dirspell: forgive small typos in paths
shopt -s autocd cdspell dirspell globstar checkjobs no_empty_cmd_completion
