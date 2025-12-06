# Verifikasi Konfigurasi Google Sign-In

Error code 10 (DEVELOPER_ERROR) masih muncul. Mari kita verifikasi semua langkah:

## ✅ Checklist Verifikasi

### 1. Verifikasi SHA-1 di Firebase Console

1. Buka: https://console.firebase.google.com/
2. Pilih project: **luarsekolah-project**
3. Settings (⚙️) > **Project settings**
4. Scroll ke **"Your apps"** > Klik **Android app**
5. Di bagian **"SHA certificate fingerprints"**, pastikan ada:
   ```
   4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf
   ```
6. Jika tidak ada, klik **"Add fingerprint"** dan tambahkan

### 2. Verifikasi google-services.json

File `android/app/google-services.json` harus berisi:

```json
"oauth_client": [
  {
    "client_id": "739756010873-qis06fme2onqgfja8lol7ie5psnf3rfg.apps.googleusercontent.com",
    "client_type": 1,
    "android_info": {
      "package_name": "com.example.luarsekolah_app",
      "certificate_hash": "4c88530519f05aa864cf19274541c4f91feb36bf"
    }
  },
  {
    "client_id": "739756010873-kjfhvs7c7r4uff4bdl50jmgq4s0l32n6.apps.googleusercontent.com",
    "client_type": 3
  }
]
```

**PENTING**: `oauth_client` array **TIDAK BOLEH KOSONG** `[]`

### 3. Verifikasi Google Sign-In Method

1. Firebase Console > **Authentication** > **Sign-in method**
2. Pastikan **Google** sudah di-enable (toggle ON)
3. Jika belum:
   - Klik **Google**
   - Toggle **Enable**
   - Pilih **Support email** (pilih email project)
   - Klik **Save**

### 4. Verifikasi Package Name

File `android/app/build.gradle.kts` harus memiliki:
```kotlin
applicationId = "com.example.luarsekolah_app"
```

Harus sama persis dengan package name di Firebase Console.

### 5. Uninstall dan Install Ulang Aplikasi

**SANGAT PENTING**: Setelah update `google-services.json`, aplikasi HARUS di-uninstall dan di-install ulang.

```bash
# Uninstall
adb uninstall com.example.luarsekolah_app

# Install ulang
flutter run
```

### 6. Tunggu Beberapa Menit

Perubahan di Firebase Console memerlukan waktu 2-5 menit untuk propagate. Tunggu beberapa menit setelah:
- Menambahkan SHA-1
- Download ulang google-services.json
- Enable Google Sign-In method

## 🔍 Troubleshooting Lanjutan

Jika masih error setelah semua langkah di atas:

### A. Cek OAuth Client di Google Cloud Console

1. Buka: https://console.cloud.google.com/
2. Pilih project: **luarsekolah-project**
3. Navigate ke **APIs & Services** > **Credentials**
4. Cari **OAuth 2.0 Client IDs**
5. Pastikan ada client untuk Android dengan:
   - Package name: `com.example.luarsekolah_app`
   - SHA-1: `4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf`

### B. Verifikasi API Enabled

1. Google Cloud Console > **APIs & Services** > **Library**
2. Cari dan pastikan sudah di-enable:
   - **Google Sign-In API**
   - **Identity Toolkit API**

### C. Clear Build Cache

```bash
cd /home/server/project/luar_sekolah_app/luarsekolah_app
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get
flutter run
```

### D. Cek Log Detail

Jalankan aplikasi dengan verbose logging:
```bash
flutter run --verbose
```

Lihat log untuk error detail yang lebih lengkap.

## 📝 Catatan Penting

1. **google-services.json harus di-download ulang** setelah menambahkan SHA-1
2. **Aplikasi harus di-uninstall** sebelum install ulang
3. **Tunggu 5-10 menit** setelah perubahan di Firebase Console
4. **Package name harus sama persis** di semua tempat
5. **Google Sign-In method harus di-enable** di Firebase Authentication

## 🚨 Jika Masih Error

Jika setelah semua langkah di atas masih error, kemungkinan:
1. Ada masalah dengan keystore yang digunakan
2. Package name tidak sesuai
3. Perlu menambahkan SHA-1 untuk release keystore juga
4. Ada masalah dengan OAuth consent screen di Google Cloud Console

