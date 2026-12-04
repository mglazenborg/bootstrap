#!/bin/bash
# Set up greetd for automatic login on hyprland (uwsm).

set -euo pipefail

if [[ -t 1 ]]; then
  BOLD=$'\e[1m' BLUE=$'\e[34m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD='' BLUE='' YELLOW='' RED='' RESET=''
fi

info() { echo "${BOLD}${BLUE}==>${RESET}${BOLD} $*${RESET}"; }
skip() { echo "${YELLOW}-->${RESET} $*"; }
error() { echo "${BOLD}${RED}Error:${RESET} $*" >&2; }

info "Installing greetd"
sudo pacman -S --needed greetd

info "Writing /etc/greetd/config.toml (autologin for $USER)"
sudo tee /etc/greetd/config.toml >/dev/null <<EOF
[terminal]
vt = 1
 
[initial_session]
command = "uwsm start hyprland.desktop"
user = "$USER"
 
[default_session]
command = "agreety --cmd 'uwsm start hyprland.desktop'"
user = "greeter"
EOF

info "Enabling greetd.service (starts at next boot)"
sudo systemctl enable greetd.service
