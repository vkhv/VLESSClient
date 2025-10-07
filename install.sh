#!/bin/bash

# Installation script for VLESS Client

set -e

echo "🔧 VLESS Client Installation Script"
echo "===================================="
echo ""

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ This script is for macOS only"
    exit 1
fi

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "⚠️  Homebrew not found. Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    echo "✅ Homebrew found"
fi

# Check if Xray is installed
if ! command -v xray &> /dev/null; then
    echo "📦 Installing Xray-core..."
    brew install xray
else
    echo "✅ Xray-core already installed"
    xray version
fi

# Check if Swift is available
if ! command -v swift &> /dev/null; then
    echo "❌ Swift not found. Please install Xcode from the App Store"
    exit 1
else
    echo "✅ Swift found"
    swift --version | head -n 1
fi

echo ""
echo "🏗️  Building application..."
./build-app.sh

echo ""
echo "📲 Installing to Applications folder..."
if [ -d "/Applications/VLESSClient.app" ]; then
    echo "⚠️  Removing old version..."
    rm -rf "/Applications/VLESSClient.app"
fi

cp -r "build/VLESSClient.app" "/Applications/"

echo ""
echo "✨ Installation complete!"
echo ""
echo "🚀 To launch VLESS Client:"
echo "   - Open from Applications folder"
echo "   - Or run: open /Applications/VLESSClient.app"
echo ""
echo "📚 Next steps:"
echo "   1. Launch the app"
echo "   2. Import your VLESS URL"
echo "   3. Click 'Connect'"
echo "   4. Configure system proxy (see README.md)"
echo ""

