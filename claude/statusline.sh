#!/usr/bin/env bash
# Claude Code status line: model · folder · git branch · lines changed · context used · agent-bot.
# Claude Code pipes session info in as JSON on stdin. Glyphs are console-safe.
input=$(cat)

j() { jq -r "$1 // empty" <<<"$input" 2>/dev/null; }
model=$(j '.model.display_name')
dir=$(j '.workspace.current_dir'); [[ -n $dir ]] || dir=$(j '.cwd'); [[ -n $dir ]] || dir=$PWD

dim=$'\e[90m' cyan=$'\e[36m' mag=$'\e[35m' green=$'\e[32m' red=$'\e[31m' yel=$'\e[33m' off=$'\e[0m'
sep=" ${dim}·${off} "

out="${mag}${model:-Claude}${off}${sep}${cyan}${dir/#$HOME/\~}${off}"

branch=$(git -C "$dir" symbolic-ref --short HEAD 2>/dev/null || git -C "$dir" rev-parse --short HEAD 2>/dev/null)
if [[ -n $branch ]]; then
  dirty=""; [[ -n $(git -C "$dir" status --porcelain 2>/dev/null | head -1) ]] && dirty="${yel}!${off}"
  out+="${sep}± ${branch}${dirty}"
fi

added=$(j '.cost.total_lines_added') removed=$(j '.cost.total_lines_removed')
if [[ ${added:-0} != 0 || ${removed:-0} != 0 ]]; then
  out+="${sep}${green}+${added:-0}${off} ${red}-${removed:-0}${off}"
fi

ctx=$(j '.context_window.used_percentage')
if [[ $ctx =~ ^[0-9]+$ ]]; then
  c=$green; ((ctx >= 50)) && c=$yel; ((ctx >= 80)) && c=$red
  out+="${sep}ctx ${c}${ctx}%${off}"
fi

if systemctl --user is-active -q agent-bot 2>/dev/null; then out+="${sep}${green}●${off} bot"
else out+="${sep}${red}●${off} bot"; fi

printf '%s' "$out"
