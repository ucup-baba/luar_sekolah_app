# ✅ Checklist Final - Fix Google Sign-In Error Code 10

## Status Konfigurasi Saat Ini:
- ✅ `google-services.json` sudah benar dengan SHA-1: `d8c4130740b5b9073244fe015fb17206223f1c8a`
- ✅ OAuth client sudah ada di file
- ⚠️ **PERLU VERIFIKASI**: Google Sign-In method di Firebase Authentication

## 🔴 LANGKAH WAJIB (Lakukan Sekarang):

### 1. ✅ VERIFIKASI: Google Sign-In Method Sudah Di-Enable?

**INI YANG PALING PENTING!**

1. Buka: https://console.firebase.google.com/
2. Login dengan akun Google
3. Pilih project: **luarsekolah-project**
4. Klik **Authentication** di menu kiri
5. Klik tab **Sign-in method**
6. Cari **Google** di daftar
7. **CEK STATUS**:
   - ✅ Jika sudah **Enabled** (hijau) → Skip ke langkah 2
   - ❌ Jika **Disabled** (abu-abu) → **Klik Google** → **Toggle Enable** → **Pilih Support email** → **Save**

**CATATAN**: Jika Google Sign-In method TIDAK di-enable, Google Sign-In TIDAK AKAN BEKERJA meskipun semua konfigurasi lain sudah benar!

### 2. ✅ VERIFIKASI: SHA-1 Sudah Ada di Firebase Console?

1. Firebase Console > **Settings (⚙️)** > **Project settings**
2. Scroll ke **"Your apps"** > Klik **Android app**
3. Di **"SHA certificate fingerprints"**, pastikan ada:
   ```
   D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A
   ```
4. Jika tidak ada, klik **"Add fingerprint"** dan tambahkan

### 3. ✅ VERIFIKASI: google-services.json Sudah Terbaru?

File `android/app/google-services.json` harus berisi:
```json
"certificate_hash": "d8c4130740b5b9073244fe015fb17206223f1c8a"
```

Jika tidak sesuai:
1. Firebase Console > Project settings > Your apps > Android app
2. Klik **"Download google-services.json"**
3. Replace file `android/app/google-services.json`

### 4. ✅ UNINSTALL APLIKASI (WAJIB!)

**SANGAT PENTING**: Setelah update `google-services.json`, aplikasi HARUS di-uninstall!

```bash
adb uninstall com.example.luarsekolah_app
```

Atau uninstall manual dari emulator.

### 5. ✅ CLEAN BUILD

```bash
cd /home/server/project/luar_sekolah_app/luarsekolah_app
flutter clean
flutter pub get
```

### 6. ✅ TUNGGU 5-10 MENIT

Setelah enable Google Sign-In method di Firebase, **tunggu 5-10 menit** agar perubahan propagate.

### 7. ✅ INSTALL ULANG

```bash
flutter run
```

## 🎯 Poin Paling Penting:

**Google Sign-In method HARUS di-enable di Firebase Authentication!**

Jika Google Sign-In method belum di-enable:
- Error code 10 akan selalu muncul
- Meskipun SHA-1 sudah benar
- Meskipun google-services.json sudah benar
- Meskipun semua konfigurasi lain sudah benar

## 📋 Quick Checklist:

Sebelum test ulang, pastikan SEMUA sudah ✅:

- [ ] Google Sign-In method sudah di-enable di Firebase Authentication (PALING PENTING!)
- [ ] SHA-1 `D8:C4:13:07:40:B5:B9:07:32:44:FE:01:5F:B1:72:06:22:3F:1C:8A` sudah ada di Firebase Console
- [ ] `google-services.json` sudah di-download ulang setelah menambahkan SHA-1
- [ ] `google-services.json` berisi `certificate_hash: "d8c4130740b5b9073244fe015fb17206223f1c8a"`
- [ ] Aplikasi sudah di-uninstall dari emulator/device
- [ ] Build sudah di-clean (`flutter clean`)
- [ ] Sudah menunggu 5-10 menit setelah enable Google Sign-In method
- [ ] Aplikasi sudah di-install ulang

## 🚨 Jika Masih Error:

Jika setelah semua langkah masih error, cek:

1. **OAuth Consent Screen**: Google Cloud Console > APIs & Services > OAuth consent screen (harus dikonfigurasi)
2. **API Enabled**: Google Cloud Console > APIs & Services > Library (Google Sign-In API dan Identity Toolkit API harus enabled)
3. **Package Name**: Harus sama persis di semua tempat (`com.example.luarsekolah_app`)

