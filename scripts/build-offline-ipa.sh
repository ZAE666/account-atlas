#!/bin/bash
# Build the offline Atlas as an unsigned IPA on macOS (adapted from .github/workflows/ios.yml).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-3.0.1}"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
APP=build/Payload/Atlas.app
rm -rf build Atlas-offline.ipa
mkdir -p "$APP"

xcrun -sdk iphoneos swiftc -parse-as-library -O -swift-version 5 \
  -target arm64-apple-ios17.0 -sdk "$SDK" native/*.swift -o "$APP/Atlas"
test -f "$APP/Atlas"

cp -R icons "$APP/icons"
cp -R backgrounds "$APP/backgrounds"; rm -f "$APP/backgrounds/README.md"
cp -R avatars "$APP/avatars"; rm -f "$APP/avatars/README.md"
cp -R native/lproj/*.lproj "$APP/"
for f in "$APP"/*.lproj/InfoPlist.strings; do plutil -convert binary1 "$f"; done

BUILD=$(( $(git rev-list --count HEAD 2>/dev/null || echo 208) + 1000 ))
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" native/Info.plist > "$APP/Info.plist"

xcrun actool ios/Assets.xcassets --compile "$APP" --platform iphoneos \
  --minimum-deployment-target 17.0 \
  --app-icon AppIcon --alternate-app-icon AppIconStar --alternate-app-icon AppIconClassic \
  --output-partial-info-plist build/partial.plist --target-device iphone
/usr/libexec/PlistBuddy -c "Merge build/partial.plist" "$APP/Info.plist"
for k in DTPlatformName:iphoneos DTSDKName:iphoneos$(xcrun --sdk iphoneos --show-sdk-version); do
  /usr/libexec/PlistBuddy -c "Add :${k%%:*} string ${k#*:}" "$APP/Info.plist"
done
plutil -convert binary1 "$APP/Info.plist"
echo -n 'APPL????' > "$APP/PkgInfo"

cd build
zip -qX -D ../Atlas-offline.ipa "Payload/Atlas.app/Info.plist"
zip -qrXy ../Atlas-offline.ipa Payload -x "Payload/Atlas.app/Info.plist"
cd ..
test "$(unzip -Z1 Atlas-offline.ipa | head -1)" = "Payload/Atlas.app/Info.plist"
ls -lh Atlas-offline.ipa
echo "Done: Atlas-offline.ipa (unsigned; sign it with your own Apple ID)"
