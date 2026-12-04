#!/bin/bash
# Installs the nvidia-open-dkms driver and sets up early loading.

set -euo pipefail

# Enable the multilib repo (needed for lib32-nvidia-utils).
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
  echo "==> Enabling multilib"
  sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
fi

echo "==> Installing NVIDIA packages"
sudo pacman -Syu --needed linux-headers nvidia-open-dkms lib32-nvidia-utils

# Remove the kms hook to prevent the initramfs from containing the nouveau module.
echo "==> Removing kms hook from mkinitcpio.conf"
sudo sed -i -E '/^HOOKS=/ s/ kms([ )])/\1/' /etc/mkinitcpio.conf

echo "==> Adding NVIDIA modules to the initramfs"
echo 'MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)' |
  sudo tee /etc/mkinitcpio.conf.d/nvidia.conf >/dev/null

echo "==> Rebuilding initramfs"
sudo mkinitcpio -P

echo "==> Done. Reboot to use the NVIDIA driver."
