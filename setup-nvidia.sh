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

# Load the Nvidia modules early (smoother boot with Plymouth and Wayland) and
# remove the kms hook to prevent the initramfs from containing the nouveau module.
echo "==> Writing mkinitcpio config for NVIDIA"
sudo tee /etc/mkinitcpio.conf.d/50-nvidia.conf >/dev/null <<'EOF'
MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
HOOKS=($(printf '%s\n' "${HOOKS[@]}" | grep -vx kms))
EOF

echo "==> Rebuilding initramfs"
sudo mkinitcpio -P

echo "==> Done. Reboot to use the NVIDIA driver."
