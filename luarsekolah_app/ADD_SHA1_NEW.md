# Menambahkan SHA-1 Baru ke Firebase Console

SHA-1 Fingerprint Baru:
```
D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A
```

SHA-1 Fingerprint Sebelumnya (jika masih diperlukan):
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

### 4. Tambahkan SHA-1 Fingerprint Baru
- Scroll ke bawah ke bagian **"Your apps"**
- Klik pada **Android app** (package: `com.example.luarsekolah_app`)
- Di bagian **"SHA certificate fingerprints"**, klik **"Add fingerprint"**
- Paste SHA-1 berikut:
  ```
  D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A
  ```
- Klik **Save**

**Catatan**: Jika SHA-1 sebelumnya (`4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf`) masih ada, **JANGAN dihapus**. Tambahkan SHA-1 baru ini sebagai tambahan.

### 5. Download Ulang google-services.json
- Di halaman yang sama, klik tombol **"Download google-services.json"**
- Replace file `android/app/google-services.json` dengan file yang baru didownload
- **PENTING**: Pastikan file baru berisi `oauth_client` array dengan kedua SHA-1 (tidak kosong)

### 6. Enable Google Sign-In Method
- Di Firebase Console, buka **Authentication** > **Sign-in method**
- Pastikan **Google** sudah di-enable
- Jika belum:
  - Klik **Google**
  - Toggle **Enable**
  - Pilih **Support email** (pilih email project Anda)
  - Klik **Save**

### 7. Tunggu Beberapa Menit
- Perubahan di Firebase Console memerlukan waktu 2-5 menit untuk propagate
- Tunggu sebelum test ulang

### 8. Uninstall dan Install Ulang Aplikasi
```bash
# Uninstall
adb uninstall com.example.luarsekolah_app

# Clean build
flutter clean
flutter pub get

# Install ulang
flutter run
```

## Verifikasi

Setelah menambahkan SHA-1 baru, verifikasi bahwa:
1. ✅ SHA-1 baru sudah muncul di Firebase Console
2. ✅ SHA-1 lama (jika ada) masih ada (jangan dihapus)
3. ✅ `google-services.json` sudah di-download ulang dan di-replace
4. ✅ File `google-services.json` berisi `oauth_client` array dengan kedua SHA-1
5. ✅ Google Sign-In method sudah di-enable di Authentication

## Catatan Penting

- **Jangan hapus SHA-1 lama** jika masih diperlukan untuk debug keystore
- **Tambahkan SHA-1 baru** sebagai tambahan, bukan pengganti
- **Download ulang google-services.json** setelah menambahkan SHA-1 baru
- **Uninstall aplikasi** sebelum install ulang setelah update google-services.json
- **Tunggu 5-10 menit** setelah perubahan di Firebase Console

