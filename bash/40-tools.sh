# 40-tools: prompt, smart cd, fuzzy finder

# starship prompt. Two looks:
#   console.toml  only glyphs the console font can draw (also fine over SSH)
#   nerd.toml     icons; needs a Nerd Font (used automatically inside `glass`)
if command -v starship >/dev/null; then
  if [[ ${DOT_NERD:-0} == 1 ]]; then export STARSHIP_CONFIG="$DOTFILES/starship/nerd.toml"
  else export STARSHIP_CONFIG="$DOTFILES/starship/console.toml"; fi
  [[ ${BLE_VERSION-} ]] || PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
  eval "$(starship init bash)"
fi

# zoxide: `z dot` jumps to the best-matching folder you've been in; `zi` picks from a list
command -v zoxide >/dev/null && eval "$(zoxide init bash)"

# fzf: Ctrl-R search history · Ctrl-T insert a file · Alt-C jump into a folder · `vim **<Tab>`
if command -v fzf >/dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border=rounded --info=inline-right \
--pointer='▶' --marker='•' --prompt='› ' --separator='─' --scrollbar='│' \
--color=fg+:15,hl:5,hl+:13,info:8,prompt:4,pointer:6,marker:2,border:8,spinner:6,header:4"
  export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :300 {}' --preview-window=right:60%:border-left"
  export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --group-directories-first {} | head -200'"
  if [[ ${BLE_VERSION-} ]]; then
    ble-import -d integration/fzf-completion
    ble-import -d integration/fzf-key-bindings
  else
    eval "$(fzf --bash)"
  fi
fi

# lazygit / yazi: icons only when the font has them
if [[ ${DOT_NERD:-0} == 1 ]]; then
  export LG_CONFIG_FILE="$DOTFILES/lazygit/config.yml,$DOTFILES/lazygit/nerd.yml"
  export YAZI_CONFIG_HOME="$DOTFILES/yazi/nerd"
fi
