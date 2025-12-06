# Final Fix Google Sign-In - SHA-1 yang Benar

## ✅ SHA-1 Fingerprint yang Benar (dari debug keystore):
```
D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A
```

**Format untuk google-services.json** (tanpa colon, lowercase):
```
d8c4130740b5b9073244fe015fb17206223f1c8a
```

## 🔴 LANGKAH WAJIB (Lakukan Berurutan):

### 1. Tambahkan SHA-1 ke Firebase Console

1. **Buka**: https://console.firebase.google.com/
2. **Login** dengan akun Google
3. **Pilih project**: `luarsekolah-project`
4. **Settings (⚙️)** > **Project settings**
5. **Scroll** ke bagian **"Your apps"**
6. **Klik** pada **Android app** (package: `com.example.luarsekolah_app`)
7. Di bagian **"SHA certificate fingerprints"**:
   - **Hapus** SHA-1 lama jika ada yang salah: `4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf`
   - **Klik "Add fingerprint"**
   - **Paste** SHA-1 yang benar:
     ```
     D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A
     ```
   - **Klik Save**

### 2. Download Ulang google-services.json

1. Di halaman yang sama (Project settings > Your apps > Android app)
2. **Klik "Download google-services.json"**
3. **Replace** file `android/app/google-services.json` dengan file baru
4. **VERIFIKASI** bahwa file baru berisi:
   ```json
   "certificate_hash": "d8c4130740b5b9073244fe015fb17206223f1c8a"
   ```
   (tanpa colon, lowercase)

### 3. Enable Google Sign-In Method (PENTING!)

1. Firebase Console > **Authentication** > **Sign-in method**
2. Cari **Google** di daftar
3. **Klik Google**
4. **Toggle Enable** menjadi **ON**
5. Pilih **Support email** (pilih email project)
6. **Klik Save**

**CATATAN**: Jika Google Sign-In method belum di-enable, Google Sign-In TIDAK AKAN BEKERJA meskipun semua konfigurasi lain sudah benar!

### 4. Tunggu 5-10 Menit

**PENTING**: Setelah melakukan perubahan di Firebase Console, **tunggu 5-10 menit** agar perubahan propagate ke semua server Google.

### 5. Uninstall Aplikasi

```bash
adb uninstall com.example.luarsekolah_app
```

Atau uninstall manual dari emulator/device.

### 6. Clean Build

```bash
cd /home/server/project/luar_sekolah_app/luarsekolah_app
flutter clean
flutter pub get
```

### 7. Install Ulang

```bash
flutter run
```

## ✅ Verifikasi Setelah Setup

Setelah semua langkah, verifikasi:

1. ✅ SHA-1 `D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A` sudah ada di Firebase Console
2. ✅ `google-services.json` sudah di-download ulang dan di-replace
3. ✅ File `google-services.json` berisi `certificate_hash: "d8c4130740b5b9073244fe015fb17206223f1c8a"`
4. ✅ Google Sign-In method sudah di-enable di Firebase Authentication
5. ✅ Aplikasi sudah di-uninstall dan di-install ulang
6. ✅ Sudah menunggu 5-10 menit setelah perubahan

## 🚨 Troubleshooting

Jika masih error setelah semua langkah:

1. **Cek Google Sign-In method**: Pastikan sudah di-enable (ini yang paling sering terlewat!)
2. **Tunggu lebih lama**: Kadang perlu 10-15 menit untuk propagate
3. **Cek OAuth consent screen**: Google Cloud Console > APIs & Services > OAuth consent screen
4. **Clear app data**: Uninstall, clear cache, install ulang

## 📝 Checklist Final

Sebelum test ulang, pastikan SEMUA sudah dilakukan:

- [ ] SHA-1 `D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A` sudah ditambahkan di Firebase Console
- [ ] `google-services.json` sudah di-download ulang setelah menambahkan SHA-1
- [ ] `google-services.json` berisi `certificate_hash` yang benar: `d8c4130740b5b9073244fe015fb17206223f1c8a`
- [ ] **Google Sign-In method sudah di-enable** di Firebase Authentication (PENTING!)
- [ ] Sudah menunggu 5-10 menit setelah perubahan
- [ ] Aplikasi sudah di-uninstall dari emulator/device
- [ ] Build sudah di-clean (`flutter clean`)
- [ ] Aplikasi sudah di-install ulang

**Poin paling penting**: Pastikan **Google Sign-In method sudah di-enable** di Firebase Authentication!

