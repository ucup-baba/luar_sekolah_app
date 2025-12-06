# Menambahkan SHA-1 ke Firebase Console

SHA-1 Fingerprint Anda:
```
4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf
```

## Langkah-langkah:

### 1. Buka Firebase Console
- URL: https://console.firebase.google.com/
- Login dengan akun Google Anda

### 2. Pilih Project
- Pilih project: **luarsekolah-project**

### 3. Buka Project Settings
- Klik ikon **Settings (⚙️)** di kiri atas
- Pilih **Project settings**

### 4. Tambahkan SHA-1 Fingerprint
- Scroll ke bawah ke bagian **"Your apps"**
- Klik pada **Android app** (package: `com.example.luarsekolah_app`)
- Di bagian **"SHA certificate fingerprints"**, klik **"Add fingerprint"**
- Paste SHA-1 berikut:
  ```
  4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf
  ```
- Klik **Save**

### 5. Download ulang google-services.json
- Di halaman yang sama, klik tombol **"Download google-services.json"**
- Replace file `android/app/google-services.json` dengan file yang baru didownload
- **PENTING**: Pastikan file baru berisi `oauth_client` array (tidak kosong)

### 6. Enable Google Sign-In Method
- Di Firebase Console, buka **Authentication** > **Sign-in method**
- Pastikan **Google** sudah di-enable
- Jika belum:
  - Klik **Google**
  - Toggle **Enable**
  - Pilih **Support email** (pilih email project Anda)
  - Klik **Save**

### 7. Tunggu beberapa menit
- Perubahan di Firebase Console memerlukan waktu 2-5 menit untuk propagate
- Tunggu sebelum test ulang

### 8. Rebuild Aplikasi
```bash
cd /home/server/project/luar_sekolah_app/luarsekolah_app
flutter clean
flutter pub get
flutter run
```

## Verifikasi

Setelah menambahkan SHA-1, verifikasi bahwa:
1. ✅ SHA-1 sudah muncul di Firebase Console
2. ✅ `google-services.json` sudah di-download ulang dan di-replace
3. ✅ File `google-services.json` berisi `oauth_client` array (tidak kosong `[]`)
4. ✅ Google Sign-In method sudah di-enable di Authentication

## Troubleshooting

Jika masih error setelah setup:
1. **Tunggu 5-10 menit** - Firebase perlu waktu untuk propagate perubahan
2. **Uninstall app** dari emulator/device, lalu install ulang
3. **Cek google-services.json** - Pastikan `oauth_client` tidak kosong
4. **Clear app data** - Uninstall dan install ulang aplikasi

