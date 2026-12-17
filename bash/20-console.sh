# 20-console: on the bare Linux console, a crisp bigger font and a colour theme.
# (A real terminal has its own font and colours, so this does nothing there.)
if [[ $DOT_DISPLAY == console && -z ${TMUX:-} ]]; then
  shopt -q login_shell && font --apply   # once per login: changing font resizes the screen
  theme --apply                          # cheap: re-sends the 16 colours
fi
