#!/usr/bin/env bash
# Claude Code hook (Notification + Stop events): pings your phone on Telegram when Claude
# needs you or has finished a task, but only when nobody has touched the keyboard for 2+
# minutes (or the tmux session Claude runs in is detached). Headless runs (claude -p from
# timers and agents) are ignored. Registered in ~/.claude/settings.json by install.sh.
#   DOT_PING=0         switch it off          DOT_PING_IDLE=300  wait longer before pinging
#   DOT_PING_DRY=1     print instead of sending (for testing)
#   DOT_PING_REMOTE=1  ping for Remote Control sessions too (off: you're in the Claude app already)
set -uo pipefail
input=$(cat)
NOTIFY="${ORGANISM_NOTIFY:-$HOME/agent/notify.py}"
[[ ${DOT_PING:-1} != 0 ]] || exit 0
[[ -x $NOTIFY || ${DOT_PING_DRY:-0} == 1 ]] || exit 0

j() { jq -r "$1 // empty" <<<"$input" 2>/dev/null; }
event=$(j '.hook_event_name')
[[ $(j '.stop_hook_active') == true ]] && exit 0

# Remote Control (claude remote-control, driven from the Claude app or claude.ai): the
# keyboard here looks idle because you're typing on your phone, and the app shows every
# reply and notifies you itself, so a Telegram ping would only repeat it.
if [[ ${CLAUDE_CODE_ENVIRONMENT_KIND:-} == bridge || -n ${CLAUDE_CODE_BRIDGE_CHILD_CLI_ENTRYPOINT:-} ]]; then
  [[ ${DOT_PING_REMOTE:-0} == 1 ]] || exit 0
fi

# The terminal Claude is drawn on. None means a headless run: stay quiet.
pid=${CLAUDE_PID:-}
if [[ -z $pid ]]; then
  p=$PPID
  for _ in 1 2 3 4 5 6 7 8; do
    [[ $(ps -o comm= -p "$p" 2>/dev/null) == claude ]] && { pid=$p; break; }
    p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')
    [[ -n $p && $p != 0 ]] || break
  done
fi
tty=$(ps -o tty= -p "${pid:-$PPID}" 2>/dev/null | tr -d ' ')
[[ -n $tty && $tty != '?' ]] || exit 0

# Seconds since anyone touched the keyboard
now=$(date +%s)
if [[ -n ${TMUX:-} ]] && command -v tmux >/dev/null; then
  sess=$(tmux display -p -t "${TMUX_PANE:-}" '#{session_name}' 2>/dev/null)
  last=$(tmux list-clients -t "$sess" -F '#{client_activity}' 2>/dev/null | sort -n | tail -1)
  if [[ -z $last ]]; then idle=999999; else idle=$((now - last)); fi   # nobody attached = away
  back="Jump back in: cc (on the box or over SSH)"
else
  last=$(stat -c %X "/dev/$tty" 2>/dev/null || echo "$now")
  idle=$((now - last))
  back="It's waiting on $tty. Tip: start Claude with cc to reach it over SSH."
fi
((idle >= ${DOT_PING_IDLE:-120})) || exit 0

proj=$(j '.cwd'); proj=${proj##*/}
case $event in
  Notification)
    what=$(j '.message')
    # "waiting for your input" follows every finished turn: the Stop ping already covered it
    [[ $(j '.notification_type') == idle_prompt || $what == *"waiting for your input"* ]] && exit 0
    msg="🔔 Claude needs you · ${proj:-claude}"$'\n'"${what:-Claude is waiting for you}" ;;
  Stop)
    said=$(python3 -I - "$(j '.transcript_path')" <<'PY' 2>/dev/null
import json, sys
text = ""
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        for line in f:
            try:
                e = json.loads(line)
            except ValueError:
                continue
            if e.get("type") != "assistant":
                continue
            content = (e.get("message") or {}).get("content") or []
            parts = [c.get("text", "") for c in content if isinstance(c, dict) and c.get("type") == "text"]
            if any(p.strip() for p in parts):
                text = "\n".join(parts).strip()
except OSError:
    pass
print(text[:700] + ("…" if len(text) > 700 else ""))
PY
)
    msg="✅ Claude finished · ${proj:-claude}${said:+$'\n\n'$said}" ;;
  *) exit 0 ;;
esac
msg+=$'\n\n'"$back"

if [[ ${DOT_PING_DRY:-0} == 1 ]]; then printf '%s\n' "$msg"; else timeout 20 "$NOTIFY" "$msg" >/dev/null 2>&1; fi
exit 0
