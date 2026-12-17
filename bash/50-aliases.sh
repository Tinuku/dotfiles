# 50-aliases. Plain `ls`, `find`, `grep`, `du`, `df` are left alone on purpose:
# tutorials and servers everywhere use them. The upgrades get their own short names.

if command -v eza >/dev/null; then
  _i=''; [[ ${DOT_NERD:-0} == 1 ]] && _i=' --icons=auto'
  alias l="eza --group-directories-first$_i"                                         # quick list
  alias ll="eza -l --git --group-directories-first --time-style=relative$_i"         # details + git status
  alias la="eza -la --git --group-directories-first --time-style=relative$_i"        # ...incl. hidden files
  alias lt="eza --tree --level=2 --group-directories-first$_i"                       # tree, 2 levels
  alias tree="eza --tree --group-directories-first$_i"
  unset _i
fi
command -v bat >/dev/null && alias cat='bat -pp'    # cat, with syntax colours

alias lg=lazygit lzd=lazydocker top=btop md=glow
alias ..='cd ..' ...='cd ../..' ....='cd ../../..'
alias please='sudo $(fc -ln -1)'                     # re-run the last command with sudo
alias ports='ss -tulpn'                              # what is listening on which port
alias ip='ip -color=auto' diff='diff --color=auto'
alias reload='exec bash'                             # restart the shell after editing configs
alias update='sudo apt update && sudo apt full-upgrade && "$DOTFILES/install.sh" --update'
