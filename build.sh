#!/bin/bash
# Builds Cineo.ipa (SwiftUI, ad-hoc signed with TrollStore entitlements). Needs Xcode; no project file.
set -euo pipefail
cd "$(dirname "$0")"

OUT=build
APP="$OUT/Payload/Cineo.app"
MIN_IOS=16.0
rm -rf "$OUT"
mkdir -p "$APP"

SDK="$(xcrun --sdk iphoneos --show-sdk-path)"

echo "== app executable (swiftc)"
xcrun --sdk iphoneos swiftc \
    -target arm64-apple-ios"$MIN_IOS" \
    -sdk "$SDK" \
    -parse-as-library -O \
    -framework SwiftUI -framework UIKit -framework Foundation -framework Combine -framework WidgetKit \
    App/Sources/*.swift App/Shared/*.swift \
    -o "$APP/Cineo"

echo "== asset catalog (icon)"
xcrun actool App/Assets.xcassets --compile "$APP" --platform iphoneos \
    --minimum-deployment-target "$MIN_IOS" --target-device iphone \
    --app-icon AppIcon --output-partial-info-plist "$OUT/assets-info.plist" \
    --errors --warnings --notices --output-format human-readable-text

echo "== Info.plist"
cp App/Info.plist "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Merge $OUT/assets-info.plist" "$APP/Info.plist"
plutil -lint "$APP/Info.plist"
plutil -convert binary1 "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"

echo "== resources"
cp App/Resources/fonts/*.ttf "$APP/"
cp App/Resources/car/*.png "$APP/" 2>/dev/null || true
cp App/Resources/car/*.jpg "$APP/" 2>/dev/null || true

echo "== widget extension (.appex)"
WIDGET="$APP/PlugIns/CineoWidget.appex"
mkdir -p "$WIDGET"
xcrun --sdk iphoneos swiftc \
    -target arm64-apple-ios"$MIN_IOS" \
    -sdk "$SDK" \
    -parse-as-library -O -application-extension \
    -framework SwiftUI -framework WidgetKit -framework Foundation \
    App/Widget/*.swift App/Sources/Theme.swift App/Shared/*.swift \
    -o "$WIDGET/CineoWidget"
cp App/Widget/Info.plist "$WIDGET/Info.plist"
plutil -lint "$WIDGET/Info.plist"
plutil -convert binary1 "$WIDGET/Info.plist"
cp App/Resources/fonts/*.ttf "$WIDGET/"
printf 'XPC!????' > "$WIDGET/PkgInfo"
codesign --force --sign - --timestamp=none --generate-entitlement-der \
    --entitlements App/Widget/widget.entitlements "$WIDGET"

echo "== sign (ad-hoc + TrollStore entitlements)"
codesign --force --sign - --timestamp=none --generate-entitlement-der \
    --entitlements App/app.entitlements "$APP"

echo "== package"
(cd "$OUT" && zip -qry Cineo.ipa Payload)
ls -la "$OUT"
