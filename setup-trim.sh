#!/bin/bash
# Enable TRIM on every encrypted SSD.

set -euo pipefail

mapfile -t cryptdevs < <(lsblk -brno NAME,TYPE,DISC-MAX,PKNAME | awk '$2 == "crypt"')

for line in "${cryptdevs[@]}"; do
  read -r name _ discmax parent <<<"$line"

  if ((discmax > 0)); then
    echo "--> $name: TRIM already enabled"
    continue
  fi

  if (($(lsblk -bndo DISC-MAX "/dev/$parent") == 0)); then
    echo "--> $name: disk doesn't support TRIM (hard drive?), skipping"
    continue
  fi

  echo "==> $name: enabling TRIM"
  sudo cryptsetup --allow-discards --persistent refresh "$name" ||
    echo "Error: could not enable TRIM on $name" >&2
done

# Weekly TRIM of all mounted filesystems.
echo "==> Enabling fstrim.timer"
sudo systemctl enable --now fstrim.timer
