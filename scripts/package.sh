#!/bin/bash
# Builds "build/Bonbil.dmg" for sharing, together with its checksum.
set -euo pipefail
cd "$(dirname "$0")/.."
UNIVERSAL=1 ./scripts/build-app.sh
stage=$(mktemp -d); trap 'rm -rf "$stage"' EXIT
ditto build/Bonbil.app "$stage/Bonbil.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname Bonbil -srcfolder "$stage" -format UDZO -ov build/Bonbil.dmg >/dev/null
(cd build && shasum -a 256 Bonbil.dmg | tee Bonbil.dmg.sha256)
