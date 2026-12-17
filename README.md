# dotfiles

This repo contains all my configuration files and some utilities to install them.

You just need to know that i really, really love monokai themes

## Installation

- `install-minimal.sh` copies the shell and editor config (zsh, `.zprofile`, powerlevel10k, helix, atuin, zoxide, dprint), the Claude Code config and the opencode config with `oc-delegate`, for a server, a VPS or termux. It needs `jq` but no `.env` and no desktop. `.zshrc` skips zoxide when it is not installed, and sets `HELIX_RUNTIME` only when `~/code/helix/runtime` exists. `.zprofile` skips `fastfetch` when it is not installed.
- `install.sh` runs `install-minimal.sh`, then copies the desktop configs and the scripts into `~/script`.
- `install-complete.sh` runs `install.sh`, then installs the OpenRC services, the Ergol keymap and the minegrub update service (needs `sudo`).

They all overwrite what is already there, and must be run from the repo root. `install.sh` and `install-complete.sh` need a `.env` file (not tracked) at the repo root, in JSON. Start from the template with `cp .env.example .env`:

```json
{
  "rclone_client_id": "...",
  "rclone_client_secret": "...",
  "rclone_token": "...",
  "ap_password": "..."
}
```

### Artix

`artix.sh` and `artix-chrooted.sh` are bash scripts to simplify artix installation (after creating partition).
They require a ROOT partition label (and an ESP one if you are on UEFI) and then execute some generic commands.
This program is limited (no other partition for HOME for example) and created for my specific usage (fr keyboard, Paris time, en_US language),
but it's a small and cool bootstrapping if you are french (adding your user to sudoers, installing grub, configuring locale...).
To use them, copy the two files on another drive mounted during the installation. After creating your partitions, you can just launch `artix.sh`,
it will automatically mount the ROOT disk, install linux and chroot on it to do some basic configuration.

## zsh

I use [powerlevel10k](https://github.com/romkatv/powerlevel10k) to configure my zsh, with zsh-helix-mode, zsh-syntax-highlighting and zsh-autosuggestions (all vendored in `.zsh/`).
There is also a lot of custom keybindings and aliases in `.zshrc` file. History search goes through atuin, and `cd` through zoxide (`.config/.zoxide`).

### .zprofile

This file is used to launch some programs at login (dbus, ssh-agent, OpenRC user services).

## Script

This directory includes some useful scripts used mainly in sway: luminosity, init and exit, wallpaper cycling, battery economy mode (`eco.sh`, `eco+.sh`), a wifi access point (`ap.sh`), VPNs, and `oc-delegate` (see below).

## Services

This directory stores some OpenRC services I use: mounting google drive with rclone, unblocking rfkill, and updating the minegrub theme.
`install-complete.sh` copies them into `/etc/init.d` and enables them.

## Wallpapers

Just some minecraft, ghibli and fractal wallpapers

## dprint

Code formatter used in my helix config

## .config

- **alacritty**: monokai themed terminal
- **sway**, **waybar**, **swaync**, **swaynag**: desktop, bar, notifications and dialogs
- **helix**: custom monokai theme and configuration. The runtime dir also contains custom queries for better syntax highlighting, especially for web languages.
- **kanata**: multi-layer keyboard on a classical one
- **atuin**: shell history
- **gammastep**: blue-light reducer
- **rclone**: mount google drive as a normal directory (credentials come from `.env`)
- **zathura**: PDF reader
- **opencode**: see the Claude Code section

## Layout

Custom ergol layout in xkb format (`ergol.xkb_symbols`), installed by `install-complete.sh` for both X/Wayland and the console.

## Claude Code

`.claude/` holds my user-level Claude Code config: `settings.json` (hooks, model, effort, skill overrides, plugins), the global `CLAUDE.md` with `RTK.md`, and the notification icon.
The hooks need `rtk`, `codegraph`, `notify-send` and `jq`.
`mcp-servers.json` holds my user-level MCP servers (codegraph). `install.sh` merges it into `~/.claude.json` rather than copying that file, because `~/.claude.json` also contains account info, caches and per-project state.
Credentials, history, memory and other runtime state are not tracked. The machine-specific `autoMode` block is left out of `settings.json`; Claude Code regenerates it after `install.sh` overwrites the file.

### Delegating to opencode

To save Claude tokens, Claude can hand mechanical work to a free opencode model (`opencode/big-pickle` by default) through `script/oc-delegate`. The `delegate` skill in `.claude/skills/` tells Claude when to delegate and requires it to review the `git diff` afterwards. Claude delegates without being asked: the global `CLAUDE.md` sets the policy, and a `PostToolUse` hook on `ExitPlanMode` reminds it to delegate the mechanical steps once a plan is approved.
The wrapper prints only the model's final answer and `git status --short`. It uses the hidden `delegate` agent defined in `.config/opencode/opencode.jsonc`, which denies access outside the working directory.
opencode 2.4.4 ignores per-command bash permission patterns, so the wrapper blocks history-changing git commands, recursive `rm` and `sudo` with PATH shims, and runs opencode `--standalone` so the shims take effect. `.config/opencode/` mirrors `~/.config/opencode` except `service.json`, which holds the local server password.
opencode loads the claude.ai skills synced into `~/.claude/skills`. `opencode.jsonc` denies the ones that are restricted in Claude's `skillOverrides`, plus `delegate`. Keep the two lists in sync.
rtk also runs in opencode: `plugins/rtk.ts` (installed by `rtk init`) rewrites shell commands through `rtk hook opencode`, and `opencode.jsonc` loads `~/.claude/RTK.md` as instructions, as Claude Code does.
Notifications match in both tools: `notify-send` fires only when a plan is ready, the agent asks a question, or a turn finishes. Claude Code uses the `PreToolUse` (`ExitPlanMode|AskUserQuestion`), `Notification` (`elicitation_dialog`) and `Stop` hooks, with its built-in alerts turned off (`preferredNotifChannel`). opencode uses `plugins/notify.ts`, which `oc-delegate` silences with `OC_NO_NOTIFY=1`.
