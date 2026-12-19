#!/bin/bash
# Real software keyboard over the shell's web view, on an iOS 26.2 simulator.
set -euo pipefail
OUT="$PWD/build/kb"; mkdir -p "$OUT"
defaults write com.apple.iphonesimulator ConnectHardwareKeyboard -bool NO
ID=$(xcrun simctl create kb "iPhone 17" "com.apple.CoreSimulator.SimRuntime.iOS-26-2")
xcrun simctl boot "$ID"
for P in 8765 8766; do python3 -m http.server $P --bind 127.0.0.1 --directory tools/kb > "$OUT/server-$P.log" 2>&1 & done
trap 'kill $(jobs -p) || true; xcrun simctl shutdown "$ID" || true' EXIT
xcodebuild -quiet -project IslandDemo.xcodeproj -scheme IslandDemo -configuration Debug -sdk iphonesimulator \
  -destination "id=$ID" -derivedDataPath build/Sim CODE_SIGN_IDENTITY=- build-for-testing
xcrun simctl bootstatus "$ID" -b
xcrun simctl spawn "$ID" defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true
xcodebuild -project IslandDemo.xcodeproj -scheme IslandDemo -configuration Debug -sdk iphonesimulator \
  -destination "id=$ID" -derivedDataPath build/Sim -resultBundlePath "$OUT/kb.xcresult" CODE_SIGN_IDENTITY=- \
  -parallel-testing-enabled NO test-without-building 2>&1 | tee "$OUT/test.log" | grep -E "^KB |error:|Test Case|TEST "
