#!/bin/bash
# Installs the nvidia-open-dkms driver and sets up early loading.

set -euo pipefail

if [[ -t 1 ]]; then
  BOLD=$'\e[1m' BLUE=$'\e[34m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD='' BLUE='' YELLOW='' RED='' RESET=''
fi

info() { echo "${BOLD}${BLUE}==>${RESET}${BOLD} $*${RESET}"; }
skip() { echo "${YELLOW}-->${RESET} $*"; }
error() { echo "${BOLD}${RED}Error:${RESET} $*" >&2; }

# Enable the multilib repo (needed for lib32-nvidia-utils).
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
  info "Enabling multilib"
  sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
fi

info "Installing NVIDIA packages"
sudo pacman -Syu --needed linux-headers nvidia-open-dkms lib32-nvidia-utils libva-nvidia-driver

# Load the Nvidia modules early (smoother boot with Plymouth and Wayland) and
# remove the kms hook to prevent the initramfs from containing the nouveau module.
info "Writing mkinitcpio config for NVIDIA"
sudo tee /etc/mkinitcpio.conf.d/50-nvidia.conf >/dev/null <<'EOF'
MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
HOOKS=($(printf '%s\n' "${HOOKS[@]}" | grep -vx kms))
EOF

info "Rebuilding initramfs"
sudo mkinitcpio -P

info "Done. Reboot to use the NVIDIA driver."
