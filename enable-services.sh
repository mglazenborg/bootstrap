#!/bin/bash
# Enable system services for installed packages.

set -euo pipefail

if [[ -t 1 ]]; then
  BOLD=$'\e[1m' BLUE=$'\e[34m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD='' BLUE='' YELLOW='' RED='' RESET=''
fi

info() { echo "${BOLD}${BLUE}==>${RESET}${BOLD} $*${RESET}"; }
skip() { echo "${YELLOW}-->${RESET} $*"; }
error() { echo "${BOLD}${RED}Error:${RESET} $*" >&2; }

# Enable and start a unit when the package is installed.
enable_for() {
  local pkg=$1 unit=$2
  if pacman -Q "$pkg" >/dev/null 2>&1; then
    info "Enabling $unit"
    sudo systemctl enable --now "$unit"
  else
    skip "Skipping $unit ($pkg not installed)"
  fi
}

enable_for networkmanager NetworkManager.service
enable_for bluez bluetooth.service
enable_for power-profiles-daemon power-profiles-daemon.service
enable_for fwupd fwupd-refresh.timer
enable_for pacman-contrib paccache.timer
