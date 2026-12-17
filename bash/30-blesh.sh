# 30-blesh: ble.sh gives bash fish-style superpowers:
#   grey autosuggestions from history as you type (→ or Ctrl-F accepts),
#   syntax highlighting (an unknown command turns red before you press Enter),
#   better Tab menus. Turn it off with DOT_BLESH=0 in ~/dotfiles/local.sh.
# It attaches at the very end (99-attach.sh), after everything else is set up.
if [[ ${DOT_BLESH:-1} != 0 && -f $HOME/.local/share/blesh/ble.sh ]]; then
  source "$HOME/.local/share/blesh/ble.sh" --noattach --rcfile "$DOTFILES/bash/blerc"
fi
