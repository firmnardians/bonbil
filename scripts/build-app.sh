#!/bin/bash
# Membuat "build/Bonbil.app". Cukup Command Line Tools, tidak perlu Xcode.
# UNIVERSAL=1 membuat satu aplikasi untuk Mac Apple silicon dan Intel.
set -euo pipefail
cd "$(dirname "$0")/.."
app="build/Bonbil.app"
binaries=()
if [ "${UNIVERSAL:-0}" = 1 ]; then
  for arch in arm64 x86_64; do
    options=(-c release --product Bonbil --triple "$arch-apple-macosx14.0" --scratch-path ".build/$arch")
    swift build "${options[@]}"
    binaries+=("$(swift build "${options[@]}" --show-bin-path)/Bonbil")
  done
else
  swift build -c release --product Bonbil
  binaries+=("$(swift build -c release --show-bin-path)/Bonbil")
fi
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/Bonbil"
# SwiftPM mencatat versi SDK sama dengan versi minimum (14.0), sehingga macOS memakai gaya kontrol lama.
# Catat SDK yang benar-benar dipakai supaya tampilannya modern.
vtool -set-build-version macos 14.0 "$(xcrun --show-sdk-version)" -replace \
  -output "$app/Contents/MacOS/Bonbil" "$app/Contents/MacOS/Bonbil"
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
cp -R Resources/Mascot "$app/Contents/Resources/"
cp LICENSE "$app/Contents/Resources/"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "Selesai: $app"
