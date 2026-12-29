#!/bin/bash
# Membuat "build/Bonbil.app". Cukup Command Line Tools, tidak perlu Xcode.
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product Bonbil
app="build/Bonbil.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$(swift build -c release --show-bin-path)/Bonbil" "$app/Contents/MacOS/"
# SwiftPM mencatat versi SDK sama dengan versi minimum (14.0), sehingga macOS memakai gaya kontrol lama.
# Catat SDK yang benar-benar dipakai supaya tampilannya modern.
vtool -set-build-version macos 14.0 "$(xcrun --show-sdk-version)" -replace \
  -output "$app/Contents/MacOS/Bonbil" "$app/Contents/MacOS/Bonbil"
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
cp -R Resources/Mascot "$app/Contents/Resources/"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "Selesai: $app"
