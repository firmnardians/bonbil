#!/bin/bash
# Rebuilds the README images in docs/images from the real app interface.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p docs/images
SNAPSHOT_DIR="$tmp" swift test ${SCRATCH_PATH:+--scratch-path "$SCRATCH_PATH"} --filter SnapshotTests/readme
python3 design/screenshots.py "$tmp" "$tmp"
swiftc -O design/render.swift -o "$tmp/render"
shot() { "$tmp/render" "$tmp/$1.html" "docs/images/$1.png" "$2" "$3"; sips -Z "$4" "docs/images/$1.png" >/dev/null; }
shot hero 1200 760 1800 & shot subscriptions 940 710 1400 & shot month 940 710 1400 & shot settings 940 710 1400 &
shot spending 940 830 1400 & shot calendar 510 690 1100 & shot download 260 64 520 & wait
