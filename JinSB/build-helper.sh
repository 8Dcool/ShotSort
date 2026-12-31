#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="../packages/ShotSortHelper-0.1.0.ipa"
tmp=$(mktemp -d)
app="$tmp/Payload/ShotSortHelper.app"
mkdir -p "$app" ../packages
cp Helper/Info.plist "$app/"
plutil -lint "$app/Info.plist"
xcrun --sdk iphoneos clang -isysroot "$(xcrun --sdk iphoneos --show-sdk-path)" \
  -target arm64-apple-ios16.0 -fobjc-arc -fblocks -Os -framework UIKit -framework Foundation -framework Photos \
  Helper/main.m -Wl,-no_adhoc_codesign -o "$app/ShotSortHelper"
(cd "$tmp" && zip -qr helper.ipa Payload)
mv "$tmp/helper.ipa" "$out"
