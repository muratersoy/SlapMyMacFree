#!/bin/bash
# build.sh — Compile and package FreeSlapMac.app
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$SCRIPT_DIR/FreeSlapMac"
BUILD="$SCRIPT_DIR/build"
APP="$BUILD/FreeSlapMac.app"
SDK=$(xcrun --show-sdk-path)

echo "🔨 Compiling FreeSlapMac..."
mkdir -p "$BUILD"

swiftc \
  "$SRC/main.swift" \
  "$SRC/AppDelegate.swift" \
  "$SRC/MainWindowController.swift" \
  "$SRC/AccelerometerManager.swift" \
  "$SRC/SlapDetector.swift" \
  "$SRC/SoundPlayer.swift" \
  -sdk "$SDK" \
  -target arm64-apple-macosx13.0 \
  -framework AppKit \
  -framework IOKit \
  -framework AVFoundation \
  -framework CoreFoundation \
  -o "$BUILD/FreeSlapMac"

echo "📦 Packaging .app bundle..."
mkdir -p "$APP/Contents/MacOS"
mkdir -p "$APP/Contents/Resources/Sounds"

cp "$BUILD/FreeSlapMac"            "$APP/Contents/MacOS/FreeSlapMac"
cp "$SRC/Info.plist"               "$APP/Contents/Info.plist"
rm -rf "$APP/Contents/Resources/Sounds"
cp -R "$SRC/Sounds"                "$APP/Contents/Resources/Sounds"

echo "✅ FreeSlapMac.app ready at $APP"
echo ""
echo "▶️  To run:"
echo "   open '$APP'"
echo ""
echo "💡 Note: First launch may require right-click → Open to bypass Gatekeeper."
