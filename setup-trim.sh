#!/bin/bash
# Enable TRIM on every encrypted SSD.

set -euo pipefail

if [[ -t 1 ]]; then
  BOLD=$'\e[1m' BLUE=$'\e[34m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD='' BLUE='' YELLOW='' RED='' RESET=''
fi

info() { echo "${BOLD}${BLUE}==>${RESET}${BOLD} $*${RESET}"; }
skip() { echo "${YELLOW}-->${RESET} $*"; }
error() { echo "${BOLD}${RED}Error:${RESET} $*" >&2; }

mapfile -t cryptdevs < <(lsblk -brno NAME,TYPE,DISC-MAX,PKNAME | awk '$2 == "crypt"')

for line in "${cryptdevs[@]}"; do
  read -r name _ discmax parent <<<"$line"

  if ((discmax > 0)); then
    skip "$name: TRIM already enabled"
    continue
  fi

  if (($(lsblk -bndo DISC-MAX "/dev/$parent") == 0)); then
    skip "$name: disk doesn't support TRIM (hard drive?), skipping"
    continue
  fi

  info "$name: enabling TRIM"
  sudo cryptsetup --allow-discards --persistent refresh "$name" ||
    error "could not enable TRIM on $name" >&2
done

# Weekly TRIM of all mounted filesystems.
info "Enabling fstrim.timer"
sudo systemctl enable --now fstrim.timer
