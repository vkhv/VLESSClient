#!/bin/bash

set -e

echo "🚀 Creating standalone VLESSClient.app bundle..."
echo ""

APP_NAME="VLESSClient"
BUILD_DIR="standalone"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

# Clean and create structure
echo "📁 Creating app structure..."
rm -rf "$BUILD_DIR"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Build release version
echo "📦 Building release version..."
swift build -c release

# Copy executable
echo "📋 Copying executable..."
cp ".build/release/$APP_NAME" "$MACOS_DIR/"

# Copy icon
if [ -f "Resources/AppIcon.icns" ]; then
    echo "🎨 Copying app icon..."
    cp "Resources/AppIcon.icns" "$RESOURCES_DIR/"
fi

# Copy Xray and dependencies
echo "🔧 Bundling Xray-core..."
if [ -f "$HOME/.local/bin/xray" ]; then
    cp "$HOME/.local/bin/xray" "$RESOURCES_DIR/"
    chmod +x "$RESOURCES_DIR/xray"
    echo "   ✓ Xray copied from ~/.local/bin/xray"
elif [ -f "/opt/homebrew/bin/xray" ]; then
    cp "/opt/homebrew/bin/xray" "$RESOURCES_DIR/"
    chmod +x "$RESOURCES_DIR/xray"
    echo "   ✓ Xray copied from /opt/homebrew/bin/xray"
elif [ -f "/usr/local/bin/xray" ]; then
    cp "/usr/local/bin/xray" "$RESOURCES_DIR/"
    chmod +x "$RESOURCES_DIR/xray"
    echo "   ✓ Xray copied from /usr/local/bin/xray"
else
    echo "   ⚠️  Xray not found - will need to be installed separately"
fi

# Copy geo data
echo "📊 Bundling geo data..."
if [ -f "$HOME/.local/bin/geoip.dat" ]; then
    cp "$HOME/.local/bin/geoip.dat" "$RESOURCES_DIR/"
    echo "   ✓ geoip.dat copied"
fi
if [ -f "$HOME/.local/bin/geosite.dat" ]; then
    cp "$HOME/.local/bin/geosite.dat" "$RESOURCES_DIR/"
    echo "   ✓ geosite.dat copied"
fi

# Create Info.plist
echo "📝 Creating Info.plist..."
cat > "$CONTENTS_DIR/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>VLESSClient</string>
    <key>CFBundleIdentifier</key>
    <string>com.vlessclient.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>VLESSClient</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2025. All rights reserved.</string>
    <key>NSSupportsAutomaticTermination</key>
    <true/>
    <key>NSSupportsSuddenTermination</key>
    <true/>
           <key>NSAppSleepDisabled</key>
           <false/>
           <key>LSUIElement</key>
           <true/>
           <key>NSHighResolutionCapable</key>
           <true/>
           <key>NSSupportsAutomaticGraphicsSwitching</key>
           <true/>
</dict>
</plist>
PLIST

# Create PkgInfo
echo "APPL????" > "$CONTENTS_DIR/PkgInfo"

# Create README for users
cat > "$BUILD_DIR/README.txt" << 'README'
VLESSClient v1.0.0
==================

INSTALLATION:
1. Drag VLESSClient.app to /Applications/
2. Right-click → Open (for first launch)
3. Import your VLESS URL and connect!

USAGE:
- Click menu bar icon for quick actions
- Use ⌘C for quick connect
- See Help tab inside app for full guide

WHAT'S INCLUDED:
✓ VLESSClient.app - Main application
✓ Xray-core - VPN engine (bundled inside)
✓ Geo data files - For routing

NO ADDITIONAL INSTALLATION REQUIRED!
This is a standalone bundle.

Enjoy your VPN! 🚀
README

echo ""
echo "✅ Standalone app created!"
echo "📍 Location: $APP_DIR"
echo ""
echo "📦 Bundled components:"
ls -lh "$RESOURCES_DIR" | grep -v "^total" | awk '{print "   " $9 " (" $5 ")"}'
echo ""
