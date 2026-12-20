# Cheat sheet

`cheat` opens this page. `q` quits, `/` searches.

## Your commands

| Command | What it does |
|---|---|
| `organism` | Vital signs: uptime, temps, RAM, disk, agents, the LOQ's Ollama, your other machines, containers, updates |
| `organism ping` | Send that panel to your Telegram |
| `organism check` | The immune system, every 5 min by itself: messages your Telegram when something breaks (an agent dies, a container crashes, turns unhealthy or keeps restarting, disk over 90%, CPU over 85°C, a reboot is due) two checks in a row, and again when it's fixed. Also notes internet outages. `--dry` shows what's wrong right now, `--test` sends a test |
| `organism heartbeat` | Every morning at 08:00: "all good" (or what's wrong, the homelab check's problems included) plus the last 24 hours: alerts, internet outages, updates, and the homelab check (`~/stacks/bin/lab-check`) if there is one. No message at 08:00 means the server is down. `--dry` shows today's |
| `systemctl --user disable --now organism-heartbeat.timer` | Stop the morning message (same with `organism-immune.timer` for the alerts) |
| `bot` / `bot logs` / `bot restart` | The Telegram agent-bot service: status, live logs, restart |
| `bot say hi` | Message yourself on Telegram |
| `cc` | Claude Code inside tmux: keeps running when you walk away. `cc` again (even over SSH) jumps back in |
| *(automatic)* | Away from the keyboard 2+ min and Claude finishes or needs your OK? Your phone gets a Telegram message with what it said. Not for Remote Control sessions: the Claude app already shows you |
| `t` | Your persistent tmux session "main" |
| `theme` / `theme next` | Console colour themes: tokyonight, catppuccin, dracula, gruvbox, nord, matrix |
| `font` / `font huge` | Console font size: small, medium, big, large, huge, stock |
| `glass` | Full-screen GPU terminal with real fonts and icons (needs `sudo ~/dotfiles/root-setup.sh` once) |
| `update` | apt upgrade + update every tool in this setup |

## Typing faster

| Keys | What happens |
|---|---|
| `→` or `Ctrl-F` | Accept the grey suggestion (it comes from your history) |
| `Ctrl-R` | Fuzzy-search everything you've ever typed |
| `Ctrl-T` | Fuzzy-find a file and paste its path (preview on the right) |
| `Alt-C` | Fuzzy-find a folder and jump into it |
| `vim **` then `Tab` | Fuzzy-complete any path |
| `z proj` | Jump to the folder you use most that matches "proj" (`zi` to pick from a list) |
| type a folder name | Enters it (no `cd` needed) |
| `Up` / `Down` | With text typed: only history lines starting with it |
| `please` | Re-run the last command with sudo |

Red text while typing = that command doesn't exist. Fix it before pressing Enter.

## Better versions of classic tools

The classics (`ls`, `find`, `grep`, `du`, `df`, `top`) still work as in every tutorial.

| Use | Instead of | Why |
|---|---|---|
| `l`, `ll`, `la`, `lt` | `ls` | Colours, git status per file, relative times, trees |
| `cat` / `bat file` | `cat` | Syntax colours (`cat` is now `bat`, plain style) |
| `fd name` | `find` | Fast, simple, skips junk |
| `rg text` | `grep -r` | Searches whole projects in milliseconds |
| `dust` | `du` | See what eats your disk, as a tree |
| `duf` | `df` | Disks at a glance |
| `btop` (`top`) | `top` | Gorgeous system monitor |
| `tldr tar` | `man tar` | The 5 examples you actually need |
| `md file.md` | `cat file.md` | Renders Markdown (try `md ~/dotfiles/README.md`) |

## Full-screen apps

| App | Keys |
|---|---|
| `lg` (lazygit) | `space` stage · `c` commit · `P` push · `p` pull · `?` all keys |
| `lzd` (lazydocker) | Containers, logs, stats. `?` all keys |
| `y` (yazi) | File manager. Arrows move, `Enter` opens, `.` hidden files, `q` quits *into* that folder |
| `btop` | `q` quits, `m` menu |
| `gh` | GitHub from the terminal: `gh auth login` once, then `gh repo create`, `gh pr list`... |

## tmux (`t` or `cc`)

| Keys | What happens |
|---|---|
| `Ctrl-b d` | Detach: everything keeps running. Back with `t` / `cc` |
| `Ctrl-b \|` / `Ctrl-b -` | Split side by side / top and bottom |
| `Alt+arrows` | Move between panes |
| `Ctrl-b c`, `Alt+1..9` | New window, jump to window |
| `Ctrl-b [` | Scroll mode (`q` leaves) |
| `Ctrl-b ?` | Every key |

The bar at the bottom shows your agents, containers and CPU temperature.

## Git

`git st` short status · `git lg` pretty history · `git undo` undo last commit (keeps changes) ·
`git amend` add staged changes to the last commit. Diffs are coloured by delta (`n`/`N` jump files).

## Console tricks

`Alt+F1`..`Alt+F6` switch between six consoles (each its own login). `Shift+PgUp` scrolls back.

## Where things live

| Path | What |
|---|---|
| `~/dotfiles/` | All of this. A git repo: commit it, push it, reuse it on your other machines |
| `~/dotfiles/bash/` | Shell setup, one numbered file per topic |
| `~/dotfiles/local.sh` | This machine only (not in git): `DOT_BLESH=0`, `DOT_SPLASH=0`, `DOT_NERD=1`, `export DOT_PING=0` (no Claude pings) or `export DOT_PING_IDLE=300` (wait 5 min) or `export DOT_PING_REMOTE=1` (pings for Remote Control sessions too) |
| `~/dotfiles/install.sh` | Re-run any time; `--update` upgrades all tools |
| `~/.config/dotfiles/devices` | Your other machines (name, address, what to check), shown by `organism` and at login |
| `~/.local/bin/` | The tools themselves (no sudo was needed) |

Undo everything: delete the `# >>> dotfiles >>>` block at the end of `~/.bashrc`.
