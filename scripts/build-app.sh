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
options=(-c release --product Bonbil -Xlinker -platform_version -Xlinker macos -Xlinker 14.0 -Xlinker "$sdk"
  -Xlinker -rpath -Xlinker @executable_path/../Frameworks)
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
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/Frameworks"
lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/Bonbil"
cp Resources/Info.plist "$app/Contents/"
# Sparkle compares build numbers, so they come from the version: 1.2.3 becomes 10203.
version=$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)
IFS=. read -r major minor patch <<< "$version"
plutil -replace CFBundleVersion -string "$((major * 10000 + minor * 100 + patch))" "$app/Contents/Info.plist"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
cp -R Resources/Mascot "$app/Contents/Resources/"
cp LICENSE THIRD-PARTY-LICENSES.txt "$app/Contents/Resources/"
# Sparkle installs updates. Its XPC services are only for sandboxed apps, and the headers only for building.
sparkle="$app/Contents/Frameworks/Sparkle.framework"
ditto "$(dirname "${binaries[0]}")/Sparkle.framework" "$sparkle"
rm -rf "$sparkle"/{XPCServices,Headers,PrivateHeaders,Modules} "$sparkle"/Versions/B/{XPCServices,Headers,PrivateHeaders,Modules}
# Sign from the inside out.
for part in "$sparkle/Versions/B/Autoupdate" "$sparkle/Versions/B/Updater.app" "$sparkle"; do codesign --force --sign - "$part"; done
# Without a paid certificate, macOS recognizes an app by the fingerprint of one exact build. Every update then counts as
# another app, which can no longer remove the reminders of the version before. So let macOS recognize it by its identifier.
identity="identifier \"$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")\""
codesign --force --sign - --requirements "=designated => $identity" "$app"
codesign --verify --deep --strict "$app"
codesign --display --requirements - "$app" 2>&1 | grep -qxF "designated => $identity" || { echo "The app has no lasting identity" >&2; exit 1; }
echo "Done: $app"
