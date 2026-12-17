#!/bin/sh
set -e

if [ ! -f .env ]; then
  echo 'install.sh: .env is missing (needs rclone_client_id, rclone_client_secret, rclone_token, ap_password)' >&2
  exit 1
fi

# Shell, editor, Claude Code and opencode config, shared with servers
./install-minimal.sh

CONFIG_PATH=$HOME/.config

cp -r .config/sway $CONFIG_PATH
cp -r .config/zathura $CONFIG_PATH
cp -r .config/gammastep $CONFIG_PATH
cp -r .config/kanata $CONFIG_PATH
cp -r .config/alacritty.toml $CONFIG_PATH
cp -r .config/waybar $CONFIG_PATH
cp -r .config/rclone $CONFIG_PATH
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

cp -r .ssh $HOME
