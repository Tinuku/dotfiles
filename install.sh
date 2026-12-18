#!/usr/bin/env bash
# ┌──────────────────────────────────────────────────────────────────┐
# │ dotfiles installer: modern CLI tools + configs, no sudo needed.  │
# │   ./install.sh            install what's missing, link configs   │
# │   ./install.sh --update   also upgrade every tool to its latest  │
# │   ./install.sh --tools    tools only, leave configs alone        │
# │ Safe to re-run. Replaced files are backed up first, to           │
# │ ~/.local/share/dotfiles/backup/<date>/                           │
# └──────────────────────────────────────────────────────────────────┘
set -uo pipefail

DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
STATE="$HOME/.local/share/dotfiles"
BACKUP="$STATE/backup/$(date +%Y%m%d-%H%M%S)"
COMPL="$HOME/.local/share/bash-completion/completions"
MAN1="$HOME/.local/share/man/man1"
UPDATE=0 TOOLS_ONLY=0
for a in "$@"; do
  case $a in
    --update) UPDATE=1 ;;
    --tools)  TOOLS_ONLY=1 ;;
    -h|--help) sed -n '3,8p' "$0" | cut -c3-; exit 0 ;;
  esac
done

mkdir -p "$BIN" "$STATE/versions" "$COMPL" "$MAN1"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [[ -t 1 ]]; then B=$'\e[1m' C=$'\e[36m' G=$'\e[32m' Y=$'\e[33m' D=$'\e[2m' N=$'\e[0m'; else B='' C='' G='' Y='' D='' N=''; fi
step() { printf '\n%s%s::%s %s%s%s\n' "$B" "$C" "$N" "$B" "$*" "$N"; }
ok()   { printf '  %s●%s %s\n' "$G" "$N" "$*"; }
skip() { printf '  %s● %s%s\n' "$D" "$*" "$N"; }
warn() { printf '  %s!%s %s\n' "$Y" "$N" "$*"; }

case "$(uname -m)" in
  x86_64)        ARCH=x86_64  GOARCH=amd64 ALT=x86_64 FFARCH=amd64 ;;
  aarch64|arm64) ARCH=aarch64 GOARCH=arm64 ALT=arm64  FFARCH=aarch64 ;;
  *) echo "Unsupported CPU: $(uname -m)"; exit 1 ;;
esac

for t in curl jq tar python3 sha256sum; do
  command -v "$t" >/dev/null || { echo "Missing $t. Install it first: sudo apt install $t"; exit 1; }
done

# ── GitHub release helpers ───────────────────────────────────────────
api() {
  curl -fsSL --retry 2 ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
    -H 'Accept: application/vnd.github+json' "https://api.github.com/repos/$1/releases/${2:-latest}"
}

# release <repo> <asset-regex> [latest|tags/x]: sets TAG A_NAME A_URL A_DIGEST (prefers musl builds)
release() {
  local json line
  json=$(api "$1" "${3:-latest}") || { warn "$1: GitHub API unreachable (rate limit? try later)"; return 1; }
  TAG=$(jq -r .tag_name <<<"$json")
  line=$(jq -r --arg rx "$2" '[.assets[] | select(.name|test($rx))]
          | sort_by(.name|test("musl")|not) | .[0] // empty
          | "\(.name)\t\(.browser_download_url)\t\(.digest // "")"' <<<"$json")
  [[ -n $line ]] || { warn "$1: no release file matches $2"; return 1; }
  IFS=$'\t' read -r A_NAME A_URL A_DIGEST <<<"$line"
}

# download: fetch A_URL to A_FILE and check it against GitHub's published SHA-256
download() {
  A_FILE="$TMP/$A_NAME"
  curl -fsSL --retry 2 -o "$A_FILE" "$A_URL" || { warn "$A_NAME: download failed"; return 1; }
  if [[ $A_DIGEST == sha256:* ]]; then
    echo "${A_DIGEST#sha256:}  $A_FILE" | sha256sum -c --quiet - >/dev/null 2>&1 \
      || { warn "$A_NAME: CHECKSUM MISMATCH, not installed"; return 1; }
    VERIFIED="sha256 verified"
  else
    VERIFIED="no checksum published"
  fi
}

unpack() {  # unpack <archive> <dir>
  mkdir -p "$2"
  case $1 in
    *.tar.gz|*.tgz) tar -xzf "$1" -C "$2" ;;
    *.tar.xz)       tar -xJf "$1" -C "$2" ;;
    *.zip)          python3 -I -c 'import sys,zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$1" "$2" ;;
    *)              cp "$1" "$2/" ;;
  esac
}

# tool <name> <repo> <asset-regex> <file-in-archive[:installed-name]>...
#   a file spec with a slash matches the end of its path (bin/gh), otherwise its name
tool() {
  local name=$1 repo=$2 rx=$3; shift 3
  local main have="" spec src dst f x
  main=${1##*:}; main=${main##*/}
  [[ -f $STATE/versions/$name ]] && have=$(<"$STATE/versions/$name")
  if [[ $UPDATE == 0 && -n $have && -x $BIN/$main ]]; then skip "$name $have"; return 0; fi
  release "$repo" "$rx" || return 0
  if [[ $TAG == "$have" && -x $BIN/$main ]]; then skip "$name $TAG (latest)"; return 0; fi
  download || return 0
  x="$TMP/$name.d"
  unpack "$A_FILE" "$x" || { warn "$name: could not unpack $A_NAME"; return 0; }
  for spec in "$@"; do
    src=${spec%%:*}; dst=${spec##*:}; dst=${dst##*/}
    if [[ $src == */* ]]; then f=$(find "$x" -type f -path "*/$src" -print -quit)
    else f=$(find "$x" -type f -name "$src" -print -quit); fi
    [[ -n $f ]] || { warn "$name: $src not found inside $A_NAME"; return 0; }
    install -m 0755 "$f" "$BIN/$dst" || { warn "$name: could not install $dst"; return 0; }
  done
  # man pages shipped in the archive
  find "$x" -type f \( -name '*.1' -o -name '*.1.gz' \) -exec cp -f {} "$MAN1/" \; 2>/dev/null
  echo "$TAG" >"$STATE/versions/$name"
  ok "$name $TAG ${have:+(was $have) }${D}[$VERIFIED]${N}"
}

# ── 1. tools ─────────────────────────────────────────────────────────
step "Tools → ~/.local/bin"
tool starship   starship/starship        "^starship-$ARCH-unknown-linux-musl\.tar\.gz$"                starship
tool eza        eza-community/eza        "^eza_$ARCH-unknown-linux-(musl|gnu)\.tar\.gz$"              eza
tool bat        sharkdp/bat              "^bat-v[0-9.]+-$ARCH-unknown-linux-(musl|gnu)\.tar\.gz$"      bat
tool fd         sharkdp/fd               "^fd-v[0-9.]+-$ARCH-unknown-linux-(musl|gnu)\.tar\.gz$"       fd
tool ripgrep    BurntSushi/ripgrep       "^ripgrep-[0-9.]+-$ARCH-unknown-linux-(musl|gnu)\.tar\.gz$"   rg
tool fzf        junegunn/fzf             "^fzf-[0-9.]+-linux_$GOARCH\.tar\.gz$"                        fzf
tool zoxide     ajeetdsouza/zoxide       "^zoxide-[0-9.]+-$ARCH-unknown-linux-musl\.tar\.gz$"          zoxide
tool delta      dandavison/delta         "^delta-[0-9.]+-$ARCH-unknown-linux-(musl|gnu)\.tar\.gz$"     delta
tool dust       bootandy/dust            "^dust-v[0-9.]+-$ARCH-unknown-linux-(musl|gnu)\.tar\.gz$"     dust
tool duf        muesli/duf               "^duf_[0-9.]+_[Ll]inux_$ALT\.tar\.gz$"                        duf
tool glow       charmbracelet/glow       "^glow_[0-9.]+_[Ll]inux_$ALT\.tar\.gz$"                       glow
tool lazygit    jesseduffield/lazygit    "^lazygit_[0-9.]+_[Ll]inux_$ALT\.tar\.gz$"                    lazygit
tool lazydocker jesseduffield/lazydocker "^lazydocker_[0-9.]+_[Ll]inux_$ALT\.tar\.gz$"                 lazydocker
tool tealdeer   tealdeer-rs/tealdeer     "^tealdeer-linux-$ARCH-musl$"                                 "tealdeer-linux-$ARCH-musl:tldr"
tool yazi       sxyazi/yazi              "^yazi-$ARCH-unknown-linux-(musl|gnu)\.zip$"                  yazi ya
tool gh         cli/cli                  "^gh_[0-9.]+_linux_$GOARCH\.tar\.gz$"                         bin/gh
tool fastfetch  fastfetch-cli/fastfetch  "^fastfetch-linux-$FFARCH\.tar\.gz$"                          bin/fastfetch

# ble.sh: fish-style autosuggestions + syntax highlighting for bash (nightly is the recommended build)
have=$(cat "$STATE/versions/blesh" 2>/dev/null || true)
if [[ $UPDATE == 0 && -n $have && -f $HOME/.local/share/blesh/ble.sh ]]; then
  skip "ble.sh nightly"
elif release akinomyoga/ble.sh '^ble-nightly\.tar\.xz$' tags/nightly; then
  if [[ $A_DIGEST == "$have" && -f $HOME/.local/share/blesh/ble.sh ]]; then
    skip "ble.sh nightly (latest)"
  elif download && unpack "$A_FILE" "$TMP/blesh.d"; then
    src=$(find "$TMP/blesh.d" -maxdepth 2 -type f -name ble.sh -print -quit)
    if [[ -n $src ]] && bash "$src" --install "$HOME/.local/share" >/dev/null 2>&1; then
      echo "$A_DIGEST" >"$STATE/versions/blesh"
      ok "ble.sh nightly ${D}[$VERIFIED]${N}"
    else
      warn "ble.sh: install step failed"
    fi
  fi
fi

# ── 2. completions + tldr pages ─────────────────────────────────────
step "Tab completions + tldr pages"
gen() { local n=$1; shift; command -v "$1" >/dev/null && "$@" >"$COMPL/$n" 2>/dev/null || rm -f "$COMPL/$n"; }
export PATH="$BIN:$PATH"
gen gh    gh completion -s bash
gen bat   bat --completion bash
gen fd    fd --gen-completions bash
gen rg    rg --generate complete-bash
gen delta delta --generate-completion bash
gen glow  glow completion bash
ok "completions for gh bat fd rg delta glow"
if command -v tldr >/dev/null; then
  if [[ ! -d $HOME/.cache/tealdeer ]] || [[ $UPDATE == 1 ]]; then
    tldr --update >/dev/null 2>&1 && ok "tldr pages downloaded" || warn "tldr --update failed (try later)"
  else skip "tldr pages"; fi
fi

[[ $TOOLS_ONLY == 1 ]] && exit 0

# ── 3. configs ───────────────────────────────────────────────────────
step "Configs (symlinked into ~/.config, originals backed up)"
backup() {  # move (or copy with --copy) a file into this run's backup folder
  local f=$1 rel dest
  rel=${f#"$HOME"/}; dest="$BACKUP/$rel"
  mkdir -p "$(dirname "$dest")"
  if [[ ${2:-} == --copy ]]; then cp -a "$f" "$dest"; else mv "$f" "$dest"; fi
  printf '  %s↳ backed up %s%s\n' "$D" "~/$rel" "$N"
}
link() {  # link <path in dotfiles> <target>
  local src="$DOT/$1" dst=$2
  mkdir -p "$(dirname "$dst")"
  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then skip "${dst/#$HOME/\~}"; return; fi
  [[ -e $dst || -L $dst ]] && backup "$dst"
  ln -s "$src" "$dst" && ok "${dst/#$HOME/\~} → dotfiles/$1"
}
link tmux/tmux.conf           "$HOME/.config/tmux/tmux.conf"
link fastfetch/config.jsonc   "$HOME/.config/fastfetch/config.jsonc"
link lazygit/config.yml       "$HOME/.config/lazygit/config.yml"
link lazydocker/config.yml    "$HOME/.config/lazydocker/config.yml"
link yazi/yazi.toml           "$HOME/.config/yazi/yazi.toml"
link yazi/theme.toml          "$HOME/.config/yazi/theme.toml"
link bash/inputrc             "$HOME/.inputrc"

# git: include our settings from ~/.gitconfig (your name/email stay yours)
if git config --global --get-all include.path 2>/dev/null | grep -qxF "$DOT/git/gitconfig"; then
  skip "~/.gitconfig includes dotfiles/git/gitconfig"
else
  [[ -f $HOME/.gitconfig ]] && backup "$HOME/.gitconfig" --copy
  git config --global --add include.path "$DOT/git/gitconfig" && ok "~/.gitconfig includes dotfiles/git/gitconfig"
fi

# bash: one block at the end of ~/.bashrc loads everything else
if grep -qF '# >>> dotfiles >>>' "$HOME/.bashrc" 2>/dev/null; then
  skip "~/.bashrc loads dotfiles"
else
  backup "$HOME/.bashrc" --copy
  cat >>"$HOME/.bashrc" <<EOF

# >>> dotfiles >>>
# Everything custom lives in $DOT/bash. Delete this block to switch it all off.
export DOTFILES="$DOT"
[ -f "\$DOTFILES/bash/init.sh" ] && . "\$DOTFILES/bash/init.sh"
# <<< dotfiles <<<
EOF
  ok "~/.bashrc loads dotfiles/bash/init.sh"
fi

# Ubuntu's wordy login MOTD → replaced by our splash (delete ~/.hushlogin to get it back)
[[ -e $HOME/.hushlogin ]] && skip "~/.hushlogin" || { touch "$HOME/.hushlogin" && ok "~/.hushlogin (quiet login, splash instead)"; }

# Claude Code status line
CS="$HOME/.claude/settings.json"
if [[ -d $HOME/.claude ]]; then
  [[ -f $CS ]] || echo '{}' >"$CS"
  if jq -e '.statusLine' "$CS" >/dev/null 2>&1; then
    skip "Claude Code status line (already set)"
  else
    backup "$CS" --copy
    jq --arg cmd "$DOT/claude/statusline.sh" '.statusLine = {type: "command", command: $cmd, padding: 0}' "$CS" >"$TMP/cs.json" \
      && cat "$TMP/cs.json" >"$CS" && ok "Claude Code status line"
  fi
fi

# Claude Code → phone pings when it finishes or needs you while you're away
NOTIFIER="$HOME/agent/notify.py"
if [[ -d $HOME/.claude && -x $NOTIFIER ]]; then
  if jq -e --arg c "$DOT/claude/notify-hook.sh" '.hooks.Stop[]?.hooks[]? | select(.command == $c)' "$CS" >/dev/null 2>&1; then
    skip "Claude Code phone pings (hooks already set)"
  else
    backup "$CS" --copy
    jq --arg c "$DOT/claude/notify-hook.sh" '
        .hooks.Notification = ((.hooks.Notification // []) + [{hooks: [{type: "command", command: $c, timeout: 30}]}])
      | .hooks.Stop         = ((.hooks.Stop // [])         + [{hooks: [{type: "command", command: $c, timeout: 30}]}])' \
      "$CS" >"$TMP/cs.json" && cat "$TMP/cs.json" >"$CS" && ok "Claude Code phone pings (Notification + Stop hooks)"
  fi
fi

# ── 4. immune system + heartbeat on Telegram (only where ~/agent/notify.py exists) ─
step "Immune system + heartbeat → Telegram"
UD="$HOME/.config/systemd/user"
if [[ -x $NOTIFIER ]] && command -v systemctl >/dev/null; then
  mkdir -p "$UD"
  cat >"$UD/organism-immune.service" <<EOF
[Unit]
Description=organism immune system: message Telegram when something breaks or recovers

[Service]
Type=oneshot
ExecStart=$DOT/bin/organism check
EOF
  cat >"$UD/organism-immune.timer" <<'EOF'
[Unit]
Description=Run the organism immune check every 5 minutes

[Timer]
OnBootSec=3min
OnUnitActiveSec=5min
AccuracySec=30s

[Install]
WantedBy=timers.target
EOF
  cat >"$UD/organism-heartbeat.service" <<EOF
[Unit]
Description=organism heartbeat: one short Telegram message a day (all good, or what is wrong)

[Service]
Type=oneshot
ExecStart=$DOT/bin/organism heartbeat
EOF
  cat >"$UD/organism-heartbeat.timer" <<'EOF'
[Unit]
Description=Send the organism heartbeat every morning at 08:00

[Timer]
OnCalendar=*-*-* 08:00:00
Persistent=true
AccuracySec=1min

[Install]
WantedBy=timers.target
EOF
  if systemctl --user daemon-reload && systemctl --user enable --now organism-immune.timer organism-heartbeat.timer >/dev/null 2>&1; then
    ok "organism-immune.timer: checks every 5 minutes, messages you only on changes"
    ok "organism-heartbeat.timer: a short message every morning at 08:00 (silence = server down)"
  else
    warn "could not enable the organism timers"
  fi
else
  skip "no ~/agent/notify.py on this machine: immune system and heartbeat not installed"
fi

# ── 5. font for `glass` (the GPU terminal); harmless if you never use it ─
step "JetBrains Mono Nerd Font → ~/.local/share/fonts"
FD="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
if [[ $UPDATE == 0 && -f $FD/JetBrainsMonoNerdFont-Regular.ttf ]]; then
  skip "JetBrainsMono Nerd Font"
elif release ryanoasis/nerd-fonts '^JetBrainsMono\.tar\.xz$' && download && unpack "$A_FILE" "$TMP/font.d"; then
  mkdir -p "$FD"
  for s in Regular Bold Italic BoldItalic; do
    cp -f "$TMP/font.d/JetBrainsMonoNerdFont-$s.ttf" "$FD/" 2>/dev/null
  done
  echo "$TAG" >"$STATE/versions/nerdfont"
  ok "JetBrainsMono Nerd Font $TAG ${D}[$VERIFIED]${N}"
fi

# ── done ─────────────────────────────────────────────────────────────
mkdir -p "$HOME/.config/dotfiles"
"$DOT/bin/theme" --write-foot >/dev/null 2>&1 || true
step "Done"
echo "  Open a fresh login to see it all:  ${B}exec bash -l${N}   (or Alt+F2 for a new console)"
echo "  Cheat sheet:  ${B}cheat${N}      Vitals:  ${B}organism${N}      Colours:  ${B}theme${N}"
[[ -d $BACKUP ]] && echo "  Backups of replaced files: ${BACKUP/#$HOME/\~}"
exit 0
