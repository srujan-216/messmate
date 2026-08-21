#!/bin/bash

echo ""
echo "===================================================="
echo "   MessMate - Run Locally"
echo "===================================================="
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ ERROR: Flutter not found in PATH"
    echo ""
    echo "Install Flutter: https://flutter.dev/docs/get-started/install"
    echo "Then add Flutter to your PATH"
    exit 1
fi

echo "✅ Flutter found"
echo ""

# Install dependencies
echo "Installing dependencies..."
echo ""
flutter pub get

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo ""
echo "✅ Dependencies installed"
echo ""
echo "===================================================="
echo "Running on Chrome..."
echo "===================================================="
echo ""

# Run on Chrome
flutter run -d chrome

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Failed to run app"
    echo ""
    echo "Troubleshooting:"
    echo "- Make sure Chrome is installed"
    echo "- Check if port 59540 is available"
    echo "- Run: flutter clean"
    echo "Then try again"
    exit 1
fi
