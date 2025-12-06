#!/bin/bash

# Script untuk mendapatkan SHA-1 fingerprint untuk Google Sign-In

echo "Mencari SHA-1 fingerprint untuk debug keystore..."
echo ""

# Cek apakah keytool tersedia
if command -v keytool &> /dev/null; then
    echo "Menggunakan keytool..."
    keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android 2>/dev/null | grep -A 5 "SHA1:"
elif [ -f "$HOME/.android/debug.keystore" ]; then
    echo "Keystore ditemukan di: $HOME/.android/debug.keystore"
    echo "Tapi keytool tidak tersedia."
    echo ""
    echo "Install keytool dengan salah satu perintah berikut:"
    echo "  sudo apt install openjdk-17-jre-headless"
    echo "  atau"
    echo "  sudo apt install openjdk-21-jre-headless"
    echo ""
    echo "Atau gunakan cara alternatif:"
    echo "1. Buka Android Studio"
    echo "2. Buka Gradle panel (di kanan)"
    echo "3. android > Tasks > android > signingReport"
    echo "4. Double-click signingReport"
    echo "5. Lihat SHA1 di output"
else
    echo "Debug keystore tidak ditemukan di: $HOME/.android/debug.keystore"
    echo ""
    echo "Cara alternatif untuk mendapatkan SHA-1:"
    echo ""
    echo "1. Menggunakan Flutter/Gradle:"
    echo "   cd android"
    echo "   ./gradlew signingReport"
    echo ""
    echo "2. Atau langsung di Firebase Console:"
    echo "   - Buka Firebase Console"
    echo "   - Project Settings > Your Apps"
    echo "   - Klik Android app"
    echo "   - Di bagian 'SHA certificate fingerprints', klik 'Add fingerprint'"
    echo "   - Firebase akan memberikan opsi untuk generate SHA-1"
fi

echo ""
echo "=========================================="
echo "CARA TERMUDAH:"
echo "=========================================="
echo "1. Buka Firebase Console: https://console.firebase.google.com/"
echo "2. Pilih project: luarsekolah-project"
echo "3. Settings > Project settings"
echo "4. Scroll ke 'Your apps' > Pilih Android app"
echo "5. Di bagian 'SHA certificate fingerprints',"
echo "   Firebase akan menampilkan SHA-1 yang sudah terdaftar"
echo "   atau klik 'Add fingerprint' untuk menambah"
echo ""
echo "Jika belum ada SHA-1, Anda bisa:"
echo "- Klik 'Add fingerprint' dan biarkan kosong (Firebase akan generate)"
echo "- Atau install keytool dan jalankan script ini lagi"

