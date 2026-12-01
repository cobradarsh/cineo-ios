#!/bin/bash
# Light sanity checks before the build.
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
need() { [ -e "$1" ] || { echo "MISSING: $1"; fail=1; }; }

need App/Info.plist
need App/app.entitlements
need App/Assets.xcassets/AppIcon.appiconset/icon_1024.png
need App/Assets.xcassets/LaunchBackground.colorset/Contents.json
need App/Resources/fonts/oxanium_bold.ttf
need App/Resources/car/xev9e_white.png

n=$(ls App/Sources/*.swift 2>/dev/null | wc -l | tr -d ' ')
[ "$n" -ge 8 ] || { echo "expected >=8 swift sources, found $n"; fail=1; }

# @main present exactly once
m=$(grep -l '@main' App/Sources/*.swift | wc -l | tr -d ' ')
[ "$m" = "1" ] || { echo "expected one @main, found $m"; fail=1; }

[ "$fail" = 0 ] && echo "sanity ok: $n swift files, resources present" || exit 1
