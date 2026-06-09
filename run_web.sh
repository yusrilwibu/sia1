#!/bin/bash
# Script untuk jalankan Flutter Web di Chrome/Chromium
# Arch Linux

# Cari Chrome/Chromium yang tersedia
CHROME_PATH=""

if command -v google-chrome-stable &> /dev/null; then
    CHROME_PATH=$(which google-chrome-stable)
elif command -v google-chrome &> /dev/null; then
    CHROME_PATH=$(which google-chrome)
elif command -v chromium &> /dev/null; then
    CHROME_PATH=$(which chromium)
elif command -v chromium-browser &> /dev/null; then
    CHROME_PATH=$(which chromium-browser)
elif [ -f "/usr/bin/google-chrome-stable" ]; then
    CHROME_PATH="/usr/bin/google-chrome-stable"
elif [ -f "/usr/bin/chromium" ]; then
    CHROME_PATH="/usr/bin/chromium"
fi

if [ -z "$CHROME_PATH" ]; then
    echo "❌ Chrome/Chromium tidak ditemukan!"
    echo "Install dengan: sudo pacman -S chromium"
    echo ""
    echo "Atau build web dan buka manual:"
    echo "  flutter build web"
    echo "  Lalu buka: build/web/index.html"
    exit 1
fi

echo "✅ Chrome ditemukan: $CHROME_PATH"
export CHROME_EXECUTABLE="$CHROME_PATH"

echo "🚀 Menjalankan Flutter Web..."
flutter run -d chrome --web-port=8080
