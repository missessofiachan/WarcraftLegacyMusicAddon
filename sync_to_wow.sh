#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WOW_BASE="/var/mnt/nvme0n1p4/Battlenet/drive_c/Program Files (x86)/World of Warcraft"

for flavor in _forever_ _retail_; do
  DEST="${WOW_BASE}/${flavor}/Interface/AddOns/WarcraftLegacyMusic"
  if [[ -d "${WOW_BASE}/${flavor}/Interface/AddOns" ]]; then
    mkdir -p "$DEST"
    cp "$DIR/WarcraftLegacyMusic.toc" "$DIR/WarcraftLegacyMusic.lua" "$DIR/TrackDurations.lua" "$DIR/Bindings.xml" "$DEST/"
    echo "Synced code to ${DEST}"
  fi
done
