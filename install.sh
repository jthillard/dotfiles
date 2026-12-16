#!/bin/sh
set -e

if [ ! -f .env ]; then
  echo 'install.sh: .env is missing (needs rclone_client_id, rclone_client_secret, rclone_token, ap_password)' >&2
  exit 1
fi

CONFIG_PATH=$HOME/.config

cp -r .config/sway $CONFIG_PATH
cp -r .config/atuin $CONFIG_PATH
cp -r .config/zathura $CONFIG_PATH
cp -r .config/.zoxide $CONFIG_PATH
cp -r .config/gammastep $CONFIG_PATH
cp -r .config/kanata $CONFIG_PATH
cp -r .config/helix $CONFIG_PATH
cp -r .config/alacritty.toml $CONFIG_PATH
cp -r .config/waybar $CONFIG_PATH
cp -r .config/rclone $CONFIG_PATH
cp -r .config/opencode $CONFIG_PATH
cp -r .config/swaync $CONFIG_PATH
cp -r .config/swaynag $CONFIG_PATH

# Rclone credentials
sed -i "s/rclone_client_id/$(cat .env | jq .rclone_client_id -r)/g" $CONFIG_PATH/rclone/rclone.conf
sed -i "s/rclone_client_secret/$(cat .env | jq .rclone_client_secret -r)/g" $CONFIG_PATH/rclone/rclone.conf
sed -i "s/rclone_token/$(cat .env | jq .rclone_token -r | sed "s/\//\\\\\//g")/g" $CONFIG_PATH/rclone/rclone.conf

mkdir $HOME/script -p
cp -r script/* $HOME/script

# AP password
sed -i "s/%AP_PASSWORD%/$(cat .env | jq .ap_password -r)/g" $HOME/script/ap.sh

cp -r wallpaper $HOME

mkdir $HOME/.logs -p

cp -r .zsh .zshrc .zshenv .zprofile .p10k.zsh .dprint.json $HOME

mkdir -p $HOME/.claude
cp -r .claude/settings.json .claude/CLAUDE.md .claude/RTK.md .claude/claude-logo.svg $HOME/.claude
mkdir -p $HOME/.claude/skills
cp -r .claude/skills/delegate $HOME/.claude/skills

# Claude MCP servers (merged into ~/.claude.json, which also holds account state)
[ -f $HOME/.claude.json ] || echo "{}" > $HOME/.claude.json
sed "s|%HOME%|$HOME|g" .claude/mcp-servers.json | jq -s ".[0].mcpServers = ((.[0].mcpServers // {}) + .[1]) | .[0]" $HOME/.claude.json - > $HOME/.claude.json.tmp && mv $HOME/.claude.json.tmp $HOME/.claude.json

cp -r .ssh $HOME
