#!/usr/bin/env bash
# Installs packages from package-lists/*.packages.
# base is always installed; you choose desktop, laptop or skip.
#
# Usage: ./install-packages.sh [desktop|laptop|skip]
#   Without an argument you are prompted.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST_DIR="$SCRIPT_DIR/package-lists"

# Enable the multilib repo (needed for lib32 packages). The -Syu below
# syncs it.
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
  echo "==> Enabling multilib"
  sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
fi

# Make sure yay-bin is installed.
if ! pacman -Q yay-bin >/dev/null 2>&1; then
  read -rp "yay-bin is not installed. Install it now? [y/N] " answer
  [[ "${answer,,}" == y* ]] || {
    echo "Stopping."
    exit 1
  }

  sudo pacman -S --needed git base-devel
  git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
  (cd /tmp/yay-bin && makepkg -si)
  rm -rf /tmp/yay-bin
fi

# Print package names from a list: strips comments (full-line and inline),
# blank lines and surrounding whitespace.
read_list() {
  awk '{ sub(/#.*/, ""); for (i = 1; i <= NF; i++) print $i }' "$LIST_DIR/$1.packages"
}

profile="${1:-}"
if [[ -z "$profile" ]]; then
  echo "1) desktop"
  echo "2) laptop"
  read -rp "Install extra packages for (Enter to skip): " choice
  case "$choice" in
  1) profile=desktop ;;
  2) profile=laptop ;;
  "") profile=skip ;;
  *)
    echo "Error: invalid choice '$choice'" >&2
    exit 1
    ;;
  esac
fi

lists=(base)
case "$profile" in
desktop | laptop) lists+=("$profile") ;;
skip) ;;
*)
  echo "Error: unknown profile '$profile' (use desktop, laptop or skip)" >&2
  exit 1
  ;;
esac

packages=()
for list in "${lists[@]}"; do
  [[ -f "$LIST_DIR/$list.packages" ]] || {
    echo "Error: $list.packages not found" >&2
    exit 1
  }
  mapfile -t -O "${#packages[@]}" packages < <(read_list "$list")
done

echo "==> Installing from: ${lists[*]} (${#packages[@]} packages)"
yay -Syu --needed "${packages[@]}"
