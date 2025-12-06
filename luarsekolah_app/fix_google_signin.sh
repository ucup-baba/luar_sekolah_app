#!/bin/bash

echo "=========================================="
echo "Fix Google Sign-In Error Code 10"
echo "=========================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Langkah 1: Verifikasi google-services.json${NC}"
if grep -q '"oauth_client":\s*\[' android/app/google-services.json && ! grep -q '"oauth_client":\s*\[\s*\]' android/app/google-services.json; then
    echo -e "${GREEN}✓ oauth_client array tidak kosong${NC}"
else
    echo -e "${RED}✗ oauth_client array kosong atau tidak ditemukan!${NC}"
    echo "  → Download ulang google-services.json dari Firebase Console"
    exit 1
fi

echo ""
echo -e "${YELLOW}Langkah 2: Clean build${NC}"
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get

echo ""
echo -e "${YELLOW}Langkah 3: Uninstall aplikasi${NC}"
echo "Menjalankan: adb uninstall com.example.luarsekolah_app"
adb uninstall com.example.luarsekolah_app 2>/dev/null || echo "Aplikasi tidak terinstall atau sudah di-uninstall"

echo ""
echo -e "${GREEN}=========================================="
echo "Langkah Manual yang HARUS Dilakukan:"
echo "==========================================${NC}"
echo ""
echo "1. Buka Firebase Console: https://console.firebase.google.com/"
echo "2. Project: luarsekolah-project"
echo "3. Settings > Project settings > Your apps > Android app"
echo "4. Verifikasi SHA-1 fingerprint sudah ada:"
echo "   4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf"
echo "5. Download ulang google-services.json"
echo "6. Replace file android/app/google-services.json"
echo "7. Authentication > Sign-in method > Enable Google"
echo "8. Tunggu 5-10 menit"
echo ""
echo -e "${YELLOW}Setelah semua langkah manual selesai, jalankan:${NC}"
echo "  flutter run"
echo ""

