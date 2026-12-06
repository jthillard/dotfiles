# dotfiles

This repo contains all my configuration files and some utilities to install them.

`artix.sh` and `artix-chrooted.sh` are bash scripts to simplify artix installation (after creating partition).
They require an ROOT partition label (and an ESP one if you are on UEFI) and then execute some generics commands.
This program is limited (no other partition for HOME for example) and created for my specific usage (fr keyboard, Paris UTC time, en_US language),
but it's a small and cool bootstraping if you are french (adding your user to sudoers, installing grub, configuring locale...).
To use them, copy the two files on another drive mounted during the installation. After creating your partitions, you can just launch `artix.sh`,
it will automatically mount the ROOT disk, install linux and chroot on it to do some basic configuration.

`install.py` allow you to install my configuration by selecting what you want, and remove other config files/lines.
IT MIGHT INTRODUCE SOME ISSUES (ex: an alias which point to a not installed package), so check if everything is ok after installation.

You just need to know that i really, really love monokai themes

## zsh

I use [powerlevel10k](https://github.com/romkatv/powerlevel10k) to configure my zsh.
There is also a lot of custom keybindings and aliases in `.zshrc` file.

### .zprofile

This file is used to launch some programms at login like audio servers.

## Script

This directory include some usefull scripts used mainly in sway, for luminosity, init and exit, or for battery economy mode.

## Services

This directory store some openrc services I use for mounting google drive, starting my asus numpad driver and unblocking rfkill.
`install-services.sh` automatically copy them inside openrc services and activate them.

## Wallpapers

Just some minecraft and ghibli wallpapers

## dprint

Code formatter used in my helix config

## .config

### alacritty

Monokai themed alacritty

### code-flags.conf

Flags needed by electron on wayland

### gammastep

Blue-light reducer

### rclone

Mount google drive as a normal directory (private keys needed)

### zathura

PDFs reader

### waybar

Custom bar for sway

### sway

Sway keybindings and config

### helix

Custom monokai theme and configuration. The runtime dir also contains custom queries for better syntax highlighting, especially for web languages.

### Layout

Custom ergol layout in xkb format.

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
