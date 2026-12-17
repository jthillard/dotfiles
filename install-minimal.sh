#!/bin/sh
# Shell, editor, Claude Code and opencode config, for servers, VPS and termux: no desktop, no secrets.
set -e

CONFIG_PATH=$HOME/.config
mkdir -p $CONFIG_PATH

cp -r .config/atuin $CONFIG_PATH
cp -r .config/.zoxide $CONFIG_PATH
cp -r .config/helix $CONFIG_PATH
cp -r .config/opencode $CONFIG_PATH

cp -r .zsh .zshrc .zshenv .zprofile .p10k.zsh .dprint.json $HOME

# Wrapper used by the delegate skill to hand work to opencode
mkdir -p $HOME/script
cp -r script/oc-delegate $HOME/script

mkdir -p $HOME/.claude
cp -r .claude/settings.json .claude/CLAUDE.md .claude/RTK.md .claude/claude-logo.svg $HOME/.claude
mkdir -p $HOME/.claude/skills
cp -r .claude/skills/delegate $HOME/.claude/skills

# Claude MCP servers (merged into ~/.claude.json, which also holds account state)
[ -f $HOME/.claude.json ] || echo "{}" > $HOME/.claude.json
sed "s|%HOME%|$HOME|g" .claude/mcp-servers.json | jq -s ".[0].mcpServers = ((.[0].mcpServers // {}) + .[1]) | .[0]" $HOME/.claude.json - > $HOME/.claude.json.tmp && mv $HOME/.claude.json.tmp $HOME/.claude.json
