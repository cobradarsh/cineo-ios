#!/bin/bash
# Builds Cineo for the iOS Simulator, boots it, and screenshots each tab. Needs Xcode.
set -euo pipefail
cd "$(dirname "$0")/.."

OUT=build-sim
APP="$OUT/Cineo.app"
MIN=16.0
rm -rf "$OUT"; mkdir -p "$APP"
SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
ARCH="$(uname -m)"

echo "== compile (simulator, $ARCH)"
xcrun --sdk iphonesimulator swiftc \
    -target "${ARCH}-apple-ios${MIN}-simulator" -sdk "$SDK" \
    -parse-as-library -O \
    -framework SwiftUI -framework UIKit -framework Foundation -framework Combine \
    App/Sources/*.swift -o "$APP/Cineo"

echo "== assets + plist + resources"
xcrun actool App/Assets.xcassets --compile "$APP" --platform iphonesimulator \
    --minimum-deployment-target "$MIN" --target-device iphone \
    --app-icon AppIcon --output-partial-info-plist "$OUT/assets.plist" \
    --output-format human-readable-text
cp App/Info.plist "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Merge $OUT/assets.plist" "$APP/Info.plist"
cp App/Resources/fonts/*.ttf "$APP/"
cp App/Resources/car/*.png "$APP/" 2>/dev/null || true
cp App/Resources/car/*.jpg "$APP/" 2>/dev/null || true

DEV="${SIM_DEVICE:-iPhone 15 Pro}"
RUN=$(xcrun simctl list runtimes | grep -Eo 'com.apple.CoreSimulator.SimRuntime.iOS-[0-9-]+' | tail -1)
echo "== simulator $DEV on $RUN"
UDID=$(xcrun simctl create cineo-sim "$DEV" "$RUN")
trap 'xcrun simctl shutdown "$UDID" >/dev/null 2>&1 || true; xcrun simctl delete "$UDID" >/dev/null 2>&1 || true' EXIT
xcrun simctl boot "$UDID"
xcrun simctl bootstatus "$UDID" -b
xcrun simctl install "$UDID" "$APP"

mkdir -p shots
xcrun simctl launch "$UDID" com.cobradarsh.cineo
sleep 5
xcrun simctl io "$UDID" screenshot shots/01-home.png
shot () { xcrun simctl openurl "$UDID" "cineo://$1" >/dev/null 2>&1 || true; sleep 2.5; xcrun simctl io "$UDID" screenshot "shots/$2.png"; }
shot charge  02-charge
shot trips   03-trips
shot health  04-health
shot remote  05-remote
shot home    06-home-again
ls -la shots
