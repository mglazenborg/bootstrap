#!/bin/bash
# Installs packages from package-lists.
# base is always installed,
# desktop or laptop optionally.

set -euo pipefail

if [[ -t 1 ]]; then
  BOLD=$'\e[1m' BLUE=$'\e[34m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD='' BLUE='' YELLOW='' RED='' RESET=''
fi

info() { echo "${BOLD}${BLUE}==>${RESET}${BOLD} $*${RESET}"; }
skip() { echo "${YELLOW}-->${RESET} $*"; }
error() { echo "${BOLD}${RED}Error:${RESET} $*" >&2; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST_DIR="$SCRIPT_DIR/package-lists"

# Enable the multilib repo (needed for lib32 packages).
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
  info "Enabling multilib"
  sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
fi

# Make sure yay-bin is installed.
if ! pacman -Q yay-bin >/dev/null 2>&1; then
  read -rp "yay-bin is not installed. Install it now? [y/N] " answer
  [[ "${answer,,}" == y* ]] || {
    error "yay-bin is required."
    exit 1
  }

  sudo pacman -S --needed git base-devel
  git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
  (cd /tmp/yay-bin && makepkg -si)
  rm -rf /tmp/yay-bin
fi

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
    error "invalid choice '$choice'" >&2
    exit 1
    ;;
  esac
fi

lists=(base)
case "$profile" in
desktop | laptop) lists+=("$profile") ;;
skip) ;;
*)
  error "unknown profile '$profile' (use desktop, laptop or skip)" >&2
  exit 1
  ;;
esac

# Print package names from a list: strips comments, blank lines and white space.
read_list() {
  awk '{ sub(/#.*/, ""); for (i = 1; i <= NF; i++) print $i }' "$LIST_DIR/$1.packages"
}

packages=()
for list in "${lists[@]}"; do
  [[ -f "$LIST_DIR/$list.packages" ]] || {
    error "$list.packages not found" >&2
    exit 1
  }
  mapfile -t -O "${#packages[@]}" packages < <(read_list "$list")
done

info "Installing from: ${lists[*]} (${#packages[@]} packages)"
yay -Syu --needed "${packages[@]}"
