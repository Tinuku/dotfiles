#!/usr/bin/env bash
# root-setup.sh: the two upgrades that need root. Read it, then run:
#     sudo ~/dotfiles/root-setup.sh
#  1. Crisp console font for the whole system (TerminusBold 12x24), so the login screen
#     matches too. Original saved as /etc/default/console-setup.bak
#  2. glass: cage (a tiny Wayland kiosk) + foot (a fast GPU terminal) + an emoji font.
#     No desktop, nothing starts on its own: you type `glass` when you want it.
# Undo: sudo apt remove cage foot fonts-noto-color-emoji
#       sudo cp /etc/default/console-setup.bak /etc/default/console-setup && sudo setupcon
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run me with sudo:  sudo $0"; exit 1; }

echo ":: 1/2  console font for every console: TerminusBold 12x24"
f=/etc/default/console-setup
[[ -f $f.bak ]] || cp -a "$f" "$f.bak"
sed -i -e 's/^CODESET=.*/CODESET="Uni2"/' \
       -e 's/^FONTFACE=.*/FONTFACE="TerminusBold"/' \
       -e 's/^FONTSIZE=.*/FONTSIZE="12x24"/' "$f"
setupcon --save >/dev/null 2>&1 || echo "   (saved; it takes effect at the next boot)"

echo ":: 2/2  glass: cage + foot + emoji font"
apt-get update -qq
apt-get install -y cage foot fonts-noto-color-emoji

echo
echo "Done. From the console (not inside tmux), type:  glass"
