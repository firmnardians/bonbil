#!/bin/bash
# Membuat "build/Bonbil.app". Cukup Command Line Tools, tidak perlu Xcode.
# UNIVERSAL=1 membuat satu aplikasi untuk Mac Apple silicon dan Intel.
set -euo pipefail
cd "$(dirname "$0")/.."
app="build/Bonbil.app"
binaries=()
# SwiftPM mencatat versi SDK sama dengan versi minimum (14.0), sehingga macOS memakai gaya kontrol lama.
# Minta linker mencatat SDK yang benar-benar dipakai. Jangan pakai vtool: alat itu crash pada sebagian hasil build, di GitHub Actions maupun di Mac.
sdk=$(xcrun --show-sdk-version)
options=(-c release --product Bonbil -Xlinker -platform_version -Xlinker macos -Xlinker 14.0 -Xlinker "$sdk")
if [ "${UNIVERSAL:-0}" = 1 ]; then
  for arch in arm64 x86_64; do
    target=(--triple "$arch-apple-macosx14.0" --scratch-path ".build/$arch")
    swift build "${options[@]}" "${target[@]}"
    binaries+=("$(swift build "${options[@]}" "${target[@]}" --show-bin-path)/Bonbil")
  done
else
  swift build "${options[@]}"
  binaries+=("$(swift build "${options[@]}" --show-bin-path)/Bonbil")
fi
for binary in "${binaries[@]}"; do
  recorded=$(otool -l "$binary" | awk '/LC_BUILD_VERSION/ { found = 1 } found && $1 ~ /^(minos|sdk)$/ { printf "%s ", $2 }')
  if [ "$recorded" != "14.0 $sdk " ]; then
    echo "Versi macOS atau SDK yang tercatat salah: $recorded" >&2
    exit 1
  fi
done
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/Bonbil"
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
cp -R Resources/Mascot "$app/Contents/Resources/"
cp LICENSE "$app/Contents/Resources/"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "Selesai: $app"
