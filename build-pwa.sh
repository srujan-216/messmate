#!/bin/bash
# MessMate Flutter Web PWA - Build Script
# ======================================
#
# This script automates the entire build process for PWA deployment
# Usage: ./build-pwa.sh [firebase|render]

set -e

echo "🚀 MessMate Flutter Web PWA - Build Script"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get deployment target (default: firebase)
DEPLOY_TARGET=${1:-"firebase"}

echo -e "${BLUE}📋 Pre-build Checks${NC}"
echo "===================="

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter not found!${NC}"
    echo "Install Flutter: https://flutter.dev/docs/get-started/install"
    exit 1
fi
echo -e "${GREEN}✅ Flutter installed${NC}"

# Check if web is enabled
if ! flutter config | grep -q "enable_web: true"; then
    echo -e "${YELLOW}⚠️  Web support not enabled${NC}"
    echo "Enabling web support..."
    flutter config --enable-web
fi
echo -e "${GREEN}✅ Web support enabled${NC}"

# Check if icons exist
if [ ! -f "web/icons/Icon-192.png" ] || [ ! -f "web/icons/Icon-512.png" ]; then
    echo -e "${YELLOW}⚠️  PWA icons not found!${NC}"
    echo "Please create icons in web/icons/ directory:"
    echo "  - Icon-192.png (192x192)"
    echo "  - Icon-512.png (512x512)"
    echo "  - Icon-180.png (180x180)"
    echo ""
    echo "Use: https://www.favicon-generator.org/"
    echo "Or run: python3 scripts/generate_icons.py"
    exit 1
fi
echo -e "${GREEN}✅ PWA icons found${NC}"

echo ""
echo -e "${BLUE}🧹 Cleaning${NC}"
echo "==========="
flutter clean
echo -e "${GREEN}✅ Clean complete${NC}"

echo ""
echo -e "${BLUE}🔨 Building Web Release${NC}"
echo "====================="
flutter build web --release

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Build failed!${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Build complete${NC}"

echo ""
echo -e "${BLUE}📊 Build Output${NC}"
echo "==============="
echo "Build directory: build/web/"
du -sh build/web/
echo ""

# Deployment
case $DEPLOY_TARGET in
    firebase)
        echo -e "${BLUE}🔥 Deploying to Firebase${NC}"
        echo "===================="
        if command -v firebase &> /dev/null; then
            firebase deploy
            echo -e "${GREEN}✅ Deployed to Firebase${NC}"
        else
            echo -e "${YELLOW}⚠️  Firebase CLI not found${NC}"
            echo "Install: npm install -g firebase-tools"
            echo "Then run: firebase deploy"
        fi
        ;;
    render)
        echo -e "${BLUE}🎨 Ready for Render${NC}"
        echo "===================="
        echo "Push to GitHub to auto-deploy:"
        echo "  git add -A"
        echo "  git commit -m 'Build: Flutter Web PWA'"
        echo "  git push origin main"
        ;;
    *)
        echo -e "${YELLOW}⚠️  Unknown deployment target: $DEPLOY_TARGET${NC}"
        echo "Usage: ./build-pwa.sh [firebase|render]"
        ;;
esac

echo ""
echo -e "${GREEN}✅ BUILD COMPLETE!${NC}"
echo ""
echo "📱 Your PWA is ready!"
echo "Test locally:"
echo "  cd build/web"
echo "  python3 -m http.server"
echo "  Visit: http://localhost:8000"
echo ""
