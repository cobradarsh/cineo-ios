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
    -framework SwiftUI -framework UIKit -framework Foundation -framework Combine -framework WidgetKit \
    App/Sources/*.swift App/Shared/*.swift -o "$APP/Cineo"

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
# Relaunch fresh onto each tab/sheet via SIMCTL_CHILD_* env — deterministic, unlike openurl.
shoot () { # $1 env value  $2 out name  $3 env var name
    # --terminate-running-process = atomic relaunch, so the env (initial tab/sheet) is re-read each time.
    env "SIMCTL_CHILD_$3=$1" xcrun simctl launch --terminate-running-process "$UDID" com.cobradarsh.cineo
    # Retry until the frame is a real rendered screen, not the dark launch screen (~68 KB).
    for i in 1 2 3 4 5 6; do
        sleep 4
        xcrun simctl io "$UDID" screenshot "shots/$2.png" >/dev/null 2>&1 || true
        sz=$(stat -f%z "shots/$2.png" 2>/dev/null || echo 0)
        echo "   $2 try $i: ${sz} bytes"
        [ "$sz" -gt 300000 ] && break
    done
}
shoot home   01-home    CINEO_TAB
shoot charge 02-charge  CINEO_TAB
shoot trips  03-trips   CINEO_TAB
shoot health 04-health  CINEO_TAB
shoot remote 05-remote  CINEO_TAB
shoot about  06-about   CINEO_SHEET
shoot update 07-update  CINEO_SHEET
ls -la shots
