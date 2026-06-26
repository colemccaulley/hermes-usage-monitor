#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="Hermes Usage Monitor"
APP_DIR="${APP_DIR:-$HOME/Applications/$APP_NAME.app}"
SRC="$ROOT/Sources/HermesUsageMonitor.swift"
BIN="$APP_DIR/Contents/MacOS/HermesUsageMonitor"

mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
swiftc "$SRC" -o "$BIN" -framework Cocoa
chmod +x "$BIN"

cat > "$APP_DIR/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key>
  <string>Hermes Usage Monitor</string>
  <key>CFBundleDisplayName</key>
  <string>Hermes Usage Monitor</string>
  <key>CFBundleIdentifier</key>
  <string>ai.hermes.usage-monitor</string>
  <key>CFBundleVersion</key>
  <string>1.0</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>CFBundleExecutable</key>
  <string>HermesUsageMonitor</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>LSUIElement</key>
  <true/>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
PLIST

plutil -lint "$APP_DIR/Contents/Info.plist" >/dev/null
echo "Built: $APP_DIR"
