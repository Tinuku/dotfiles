# ~/dotfiles/bash/init.sh: loaded from the dotfiles block at the end of ~/.bashrc.
# Runs the numbered pieces next to it, in order. Only in a real interactive terminal:
# never inside Claude Code's tool shells, so the commands Claude runs stay plain and predictable.
[[ $- == *i* && -t 0 && -t 1 && -z ${CLAUDECODE:-} ]] || return 0

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"

# Per-machine switches (not in git). Example: DOT_BLESH=0  DOT_SPLASH=0  DOT_NERD=1
[[ -f $DOTFILES/local.sh ]] && . "$DOTFILES/local.sh"

# What are we drawing on?
#   console : the bare Linux console (tty1-6): 16 colours, ~500 glyphs, no icons
#   term    : a real terminal (SSH from a laptop, `glass`, ...)
if [[ $TERM == linux ]] || { [[ -n ${TMUX:-} ]] && [[ $(tmux display -p '#{client_termname}' 2>/dev/null) == linux ]]; }; then
  export DOT_DISPLAY=console
else
  export DOT_DISPLAY=term
fi

for _dot_f in "$DOTFILES"/bash/[0-9][0-9]-*.sh; do
  . "$_dot_f"
done
unset _dot_f
