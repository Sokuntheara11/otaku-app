#!/usr/bin/env bash
# One-shot setup for running Otaku on an Android x86_64 emulator.
# Usage: bash setup_android_x64.sh
set -euo pipefail

echo "▶ Generating Android platform folder..."
flutter create . --platforms=android --org com.otaku

echo "▶ Adding INTERNET permission..."
MANIFEST="android/app/src/main/AndroidManifest.xml"
if ! grep -q "android.permission.INTERNET" "$MANIFEST"; then
  sed -i.bak 's|<application|<uses-permission android:name="android.permission.INTERNET" />\n    <application|' "$MANIFEST"
  rm -f "${MANIFEST}.bak"
fi

echo "▶ Fetching packages..."
flutter pub get

echo "✅ Done. Now boot an x86_64 AVD and run:"
echo "   flutter run --target-platform android-x64"
