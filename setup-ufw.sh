#!/bin/bash
# Sets up ufw: block all incoming connections, allow all outgoing.

if [[ -t 1 ]]; then
  BOLD=$'\e[1m' BLUE=$'\e[34m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD='' BLUE='' YELLOW='' RED='' RESET=''
fi

info() { echo "${BOLD}${BLUE}==>${RESET}${BOLD} $*${RESET}"; }
skip() { echo "${YELLOW}-->${RESET} $*"; }
error() { echo "${BOLD}${RED}Error:${RESET} $*" >&2; }

set -euo pipefail

info "Installing ufw"
sudo pacman -S --needed ufw

info "Setting default rules"
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Exceptions
sudo ufw allow 53317 # LocalSend

info "Enabling ufw"
sudo ufw --force enable

sudo systemctl enable --now ufw.service

sudo ufw status verbose
