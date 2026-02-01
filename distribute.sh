#!/bin/bash

APP_NAME="closure"
BUILD_DIR=".build/apple/Products/Release"
APP_BUNDLE="$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
DMG_NAME="$APP_NAME.dmg"
VOLUME_NAME="$APP_NAME"

echo "📦 Packaging $APP_NAME into DMG..."

rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

if [ ! -f "$BUILD_DIR/$APP_NAME" ]; then
    echo "❌ Binary not found! Please run ./build.sh first."
    exit 1
fi

cp "$BUILD_DIR/$APP_NAME" "$MACOS_DIR/$APP_NAME"
cp "Resources/Assets/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"

cat <<EOF > "$CONTENTS_DIR/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.devspace.closure</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1.1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSDocumentsFolderUsageDescription</key>
    <string>Closure needs access to scan for cache files.</string>
    <key>NSDownloadsFolderUsageDescription</key>
    <string>Closure needs access to scan for cache files.</string>
    <key>NSDesktopFolderUsageDescription</key>
    <string>Closure needs access to scan for cache files.</string>
</dict>
</plist>
EOF

echo "🔏 Signing app bundle..."
codesign --force --deep --sign - "$APP_BUNDLE"

echo "💿 Creating DMG..."
rm -f "$DMG_NAME"
hdiutil create -volname "$VOLUME_NAME" -srcfolder "$APP_BUNDLE" -ov -format UDZO "$DMG_NAME"

echo "✅ Success! $DMG_NAME created."
