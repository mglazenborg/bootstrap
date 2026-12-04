#!/bin/bash
# Creates an unencrypted default keyring.

set -euo pipefail

if [[ -t 1 ]]; then
  BOLD=$'\e[1m' BLUE=$'\e[34m' YELLOW=$'\e[33m' RED=$'\e[31m' RESET=$'\e[0m'
else
  BOLD='' BLUE='' YELLOW='' RED='' RESET=''
fi

info() { echo "${BOLD}${BLUE}==>${RESET}${BOLD} $*${RESET}"; }
skip() { echo "${YELLOW}-->${RESET} $*"; }
error() { echo "${BOLD}${RED}Error:${RESET} $*" >&2; }

KEYRING_DIR="$HOME/.local/share/keyrings"
KEYRING_FILE="$KEYRING_DIR/Default_keyring.keyring"
DEFAULT_FILE="$KEYRING_DIR/default"

if ! pacman -Q gnome-keyring >/dev/null 2>&1; then
  error "gnome-keyring is not installed. Stopping." >&2
  exit 1
fi

if [[ -e "$KEYRING_FILE" ]]; then
  skip "$KEYRING_FILE already exists, leaving it alone."
  exit 0
fi

mkdir -p "$KEYRING_DIR"
chmod 700 "$KEYRING_DIR"

cat >"$KEYRING_FILE" <<EOF
[keyring]
display-name=Default keyring
ctime=$(date +%s)
mtime=0
lock-on-idle=false
lock-after=false
EOF
chmod 600 "$KEYRING_FILE"

echo "Default_keyring" >"$DEFAULT_FILE"
chmod 644 "$DEFAULT_FILE"

info "Keyring created. Log out and back in for it to take effect."
