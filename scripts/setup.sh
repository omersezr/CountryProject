#!/bin/bash

# Cüzdanım - Setup Script
# This script automates the initial setup process

set -e

echo "🚀 Starting Cüzdanım setup..."
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed!"
    echo "Please install Flutter from: https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter found: $(flutter --version | head -n 1)"
echo ""

# Check Flutter version
FLUTTER_VERSION=$(flutter --version | head -n 1 | grep -oE '[0-9]+\.[0-9]+' | head -n 1)
echo "📦 Flutter version: $FLUTTER_VERSION"
echo ""

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean
echo ""

# Get dependencies
echo "📥 Getting dependencies..."
flutter pub get
echo ""

# Generate Isar code
echo "⚙️  Generating Isar database code..."
dart run build_runner build --delete-conflicting-outputs
echo ""

# Check for connected devices
echo "📱 Checking for connected devices..."
flutter devices
echo ""

# Run Flutter doctor
echo "🏥 Running Flutter doctor..."
flutter doctor
echo ""

echo "✅ Setup complete!"
echo ""
echo "📝 Next steps:"
echo "1. Connect a device or start an emulator"
echo "2. Run: flutter run"
echo "3. For release build: flutter build apk --release"
echo ""
echo "📚 For more information, see SETUP_GUIDE.md"
echo ""
echo "Happy coding! 🎉"

