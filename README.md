# dotfiles

My Linux setup, built to run on the bare console of a headless home server
and to look just as good over SSH. One command sets up any Linux machine, **no root needed**:

```sh
git clone <this repo> ~/dotfiles && ~/dotfiles/install.sh
```

## What you get

- **Shell:** bash with fish-style autosuggestions and syntax highlighting (ble.sh), a two-line
  [starship](https://starship.rs) prompt, fuzzy history/file/folder search (fzf), smart `cd` (zoxide).
- **Tools:** eza, bat, fd, ripgrep, delta, dust, duf, glow, tealdeer, lazygit, lazydocker, yazi, gh,
  fastfetch. Downloaded from each project's GitHub releases into `~/.local/bin`, every file
  checked against GitHub's published SHA-256. Works on x86_64 and arm64 (Raspberry Pi).
- **The bare console, upgraded:** crisp Terminus font (`font`), six colour themes (`theme`), and a
  prompt that only uses glyphs the console font can actually draw.
- **`organism`:** a vitals panel for the machine and the agents that live on it (systemd user
  services and timers), the Ollama box it borrows GPU from, your other machines on the network
  (listed in `~/.config/dotfiles/devices`), Docker containers, updates.
  Also in the tmux status bar and the login splash. `organism ping` sends it to Telegram.
- **An immune system:** `organism check` runs every 5 minutes (a systemd user timer) and messages
  you on Telegram when something breaks or recovers: an agent dies, a container crashes or turns
  unhealthy, something crash-loops (restarts 3+ times in half an hour, which looks "running" at
  any single glance), the disk fills up, the CPU overheats, a reboot is due. A problem must show up twice in
  a row before it alerts, and each change is sent once, so it stays quiet until something happens.
  It also notes internet outages.
- **A heartbeat:** every morning at 08:00, one short message: all good (or what's wrong) and the
  last 24 hours: alerts, outages, updates installed, plus the result of `~/stacks/bin/lab-check` when
  the machine has one. If it doesn't arrive, the server is down,
  the one thing the immune system can't tell you itself.
- **`glass`:** a GPU terminal (cage + foot) straight on the bare metal, no desktop:
  JetBrains Mono Nerd Font, 24-bit colour, emoji, images.
- **`cc`:** Claude Code in a tmux session that survives disconnects. When Claude finishes or needs
  your OK while you've been away from the keyboard for 2+ minutes, your phone gets a Telegram
  message with what it said (Claude Code hooks, `claude/notify-hook.sh`). Remote Control sessions
  (driven from the Claude app) don't ping: the app shows you already.

The Telegram parts need an executable `~/agent/notify.py "text"` that messages you (mine is a small
bot); without it the installer skips them.

`cheat` shows every command and key. Details per topic live in the files themselves.

## Layout

```
install.sh        tools + config links (re-run safe, --update upgrades)
root-setup.sh     optional, needs sudo: system console font + glass packages
bash/             init.sh loads 10-env … 99-attach in order
bin/              organism, theme, font, glass, cheat
starship/         console.toml (console-safe glyphs), nerd.toml (icons)
tmux/ fastfetch/ git/ lazygit/ lazydocker/ yazi/ foot/ claude/
local.sh          per-machine switches, not committed
```

## Undo

Delete the `# >>> dotfiles >>>` block at the end of `~/.bashrc`. Replaced files were backed up
to `~/.local/share/dotfiles/backup/`.
