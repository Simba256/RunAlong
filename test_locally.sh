#!/bin/bash

# RunAlong Testing Script
# This script helps you quickly test the app on your local machine

set -e  # Exit on any error

echo "🏃 RunAlong Testing Script"
echo "======================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Flutter installation
echo -n "Checking Flutter installation... "
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}✗ Flutter not found${NC}"
    echo "Please install Flutter from https://flutter.dev/docs/get-started/install"
    exit 1
fi
echo -e "${GREEN}✓${NC}"

# Check Flutter version
echo -n "Flutter version: "
flutter --version | head -1

echo ""

# Check if we're in the right directory
if [ ! -f "pubspec.yaml" ]; then
    echo -e "${RED}✗ Not in project root directory${NC}"
    echo "Please run this script from the RunAlong root directory"
    exit 1
fi

# Install dependencies
echo ""
echo "📦 Installing dependencies..."
flutter pub get

# Check for Firebase config
echo ""
echo -n "Checking Firebase configuration... "
if [ ! -f "android/app/google-services.json" ]; then
    echo -e "${YELLOW}⚠ google-services.json not found${NC}"
    echo "You need to add your Firebase configuration file:"
    echo "  1. Download from Firebase Console"
    echo "  2. Place in android/app/"
    echo ""
else
    echo -e "${GREEN}✓${NC}"
fi

# Run Flutter analyze
echo ""
echo "🔍 Running code analysis..."
if flutter analyze; then
    echo -e "${GREEN}✓ No issues found!${NC}"
else
    echo -e "${YELLOW}⚠ Some warnings found (may be okay)${NC}"
fi

# Check for connected devices
echo ""
echo "📱 Checking for connected devices..."
flutter devices

# Ask user if they want to run
echo ""
echo "======================================"
echo "Ready to run the app!"
echo ""
echo "Options:"
echo "  1) Run in debug mode (with hot reload)"
echo "  2) Run in release mode (better performance)"
echo "  3) Run tests"
echo "  4) Exit"
echo ""
read -p "Choose an option (1-4): " choice

case $choice in
    1)
        echo ""
        echo "🚀 Starting app in debug mode..."
        echo "Press 'r' for hot reload, 'R' for hot restart, 'q' to quit"
        flutter run
        ;;
    2)
        echo ""
        echo "🚀 Starting app in release mode..."
        flutter run --release
        ;;
    3)
        echo ""
        echo "🧪 Running tests..."
        if flutter test; then
            echo -e "${GREEN}✓ All tests passed!${NC}"
        else
            echo -e "${RED}✗ Some tests failed${NC}"
        fi
        ;;
    4)
        echo "Exiting..."
        exit 0
        ;;
    *)
        echo "Invalid option"
        exit 1
        ;;
esac

echo ""
echo "======================================"
echo "Testing complete!"
echo ""
echo "Next steps:"
echo "  1. Deploy Firebase security rules (see FIREBASE_SECURITY_SETUP.md)"
echo "  2. Follow TESTING_GUIDE.md for comprehensive testing"
echo "  3. Test with 2 devices to verify real-time sync"
echo ""
