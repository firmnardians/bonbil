#!/bin/bash
# Builds "build/Bonbil.app". Needs only the Command Line Tools, not Xcode.
# UNIVERSAL=1 builds one app for both Apple silicon and Intel Macs.
set -euo pipefail
cd "$(dirname "$0")/.."
app="build/Bonbil.app"
binaries=()
# SwiftPM records the minimum version (14.0) as the SDK version, which makes macOS use the old control style.
# Ask the linker to record the SDK that is really used. Do not use vtool: it crashes on some builds, both on GitHub Actions and locally.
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
    echo "Wrong macOS or SDK version recorded: $recorded" >&2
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
echo "Done: $app"
