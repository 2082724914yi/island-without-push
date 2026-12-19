#!/bin/bash
# Runs the shell on an iOS 26.2 simulator against a local page and records whether Apple's glass renders.
set -euo pipefail
OUT="$PWD/build/glass"; mkdir -p "$OUT"
ID=$(xcrun simctl create glass "iPhone 17" "com.apple.CoreSimulator.SimRuntime.iOS-26-2")
xcrun simctl boot "$ID"
python3 -u -m http.server 8765 --bind 127.0.0.1 --directory tools/glass > "$OUT/server.log" 2>&1 &
SERVER=$!; trap 'kill $SERVER; xcrun simctl shutdown "$ID" || true' EXIT
xcodebuild -quiet -project IslandDemo.xcodeproj -scheme IslandDemo -configuration Debug -sdk iphonesimulator \
  -destination "id=$ID" -derivedDataPath build/Sim CODE_SIGNING_ALLOWED=NO build
xcrun simctl bootstatus "$ID" -b
xcrun simctl install "$ID" build/Sim/Build/Products/Debug-iphonesimulator/IslandDemo.app
B=com.xiaoyi.island
xcrun simctl launch "$ID" $B -server.url http://127.0.0.1:8765 -server.token test -notifications.asked.v1 YES -standby.enabled NO
for _ in $(seq 120); do grep -q '/report' "$OUT/server.log" && break; sleep 1; done
xcrun simctl io "$ID" screenshot "$OUT/glass.png"
grep '/report' "$OUT/server.log"
