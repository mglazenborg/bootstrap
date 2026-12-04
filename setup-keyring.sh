#!/bin/bash
# Creates an unencrypted default keyring.

set -euo pipefail

KEYRING_DIR="$HOME/.local/share/keyrings"
KEYRING_FILE="$KEYRING_DIR/Default_keyring.keyring"
DEFAULT_FILE="$KEYRING_DIR/default"

if ! pacman -Q gnome-keyring >/dev/null 2>&1; then
  echo "gnome-keyring is not installed. Stopping." >&2
  exit 1
fi

if [[ -e "$KEYRING_FILE" ]]; then
  echo "$KEYRING_FILE already exists, leaving it alone."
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

echo "Keyring created. Log out and back in for it to take effect."
