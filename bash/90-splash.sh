# 90-splash: logo + vitals when you log in (console or SSH), instead of Ubuntu's wordy MOTD.
# Off: DOT_SPLASH=0 in ~/dotfiles/local.sh. Ubuntu's MOTD back: rm ~/.hushlogin
if shopt -q login_shell && [[ -z ${TMUX:-} && ${DOT_SPLASH:-1} != 0 ]] && command -v fastfetch >/dev/null; then
  fastfetch
fi
