# 60-functions

# mkcd <dir>: make a folder and step into it
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# y: yazi file manager; when you quit (q), the shell lands in the folder you were browsing
y() {
  local tmp cwd
  tmp=$(mktemp -t yazi-cwd.XXXXXX)
  yazi "$@" --cwd-file="$tmp"
  cwd=$(<"$tmp")
  [[ -n $cwd && $cwd != "$PWD" ]] && cd -- "$cwd"
  rm -f -- "$tmp"
}

# t [name]: a tmux session that survives logout. Detach with Ctrl-b d, come back with `t`
# (from this console or over SSH from the laptop).
t() { tmux new-session -A -s "${1:-main}"; }

# cc [dir]: Claude Code inside tmux, so it keeps working when you walk away or disconnect.
# Run `cc` again from anywhere (SSH too) to jump back into the same session.
cc() {
  if ! tmux has-session -t claude 2>/dev/null; then
    tmux new-session -d -s claude -c "${1:-$PWD}"
    tmux send-keys -t claude 'claude' Enter
  fi
  if [[ -n ${TMUX:-} ]]; then tmux switch-client -t claude; else tmux attach -t claude; fi
}

# bot: the Telegram agent-bot service
bot() {
  case ${1:-status} in
    status)     systemctl --user status agent-bot --no-pager -n 5 ;;
    logs)       journalctl --user -u agent-bot -n 50 -f ;;
    restart)    systemctl --user restart agent-bot && echo "agent-bot restarted" ;;
    start|stop) systemctl --user "$1" agent-bot ;;
    say)        shift; "$HOME/agent/notify.py" "$*" ;;
    *)          echo "usage: bot [status|logs|restart|start|stop|say <text>]" ;;
  esac
}

# extract <archive>: unpack anything
extract() {
  [[ -f $1 ]] || { echo "extract: no such file: $1"; return 1; }
  case $1 in
    *.tar.gz|*.tgz)   tar -xzf "$1" ;;
    *.tar.xz|*.txz)   tar -xJf "$1" ;;
    *.tar.bz2|*.tbz2) tar -xjf "$1" ;;
    *.tar.zst)        tar --zstd -xf "$1" ;;
    *.tar)            tar -xf "$1" ;;
    *.zip)            python3 -m zipfile -e "$1" . ;;
    *.gz)             gunzip -k "$1" ;;
    *.xz)             unxz -k "$1" ;;
    *.bz2)            bunzip2 -k "$1" ;;
    *) echo "extract: don't know how to unpack $1"; return 1 ;;
  esac
}

# serve [port]: share the current folder over HTTP (only reachable if the firewall allows the port)
serve() { python3 -m http.server "${1:-8000}"; }
