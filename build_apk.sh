#!/bin/bash
echo "Building Flutter APK for Android..."

# Navigate to flutter app directory
cd flutter_app || exit

echo "Fetching dependencies..."
flutter pub get

echo "Building release APK..."
flutter build apk --release

echo "Build complete!"
echo "APK Location: flutter_app/build/app/outputs/flutter-apk/app-release.apk"
echo ""
echo "Installation Instructions:"
echo "1. Enable 'Unknown Sources' in Android Settings -> Security"
echo "2. Connect device and run: adb install build/app/outputs/flutter-apk/app-release.apk"
echo "3. Or transfer the APK file to your phone via USB/Bluetooth and install manually."
