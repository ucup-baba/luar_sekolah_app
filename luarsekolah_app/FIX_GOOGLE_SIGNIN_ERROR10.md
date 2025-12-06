# Fix Google Sign-In Error Code 10 (DEVELOPER_ERROR)

Error code 10 masih muncul meskipun konfigurasi sudah benar. Berikut langkah-langkah untuk memperbaikinya:

## 🔴 LANGKAH WAJIB (Harus Dilakukan Berurutan)

### 1. Verifikasi di Firebase Console

#### A. Cek SHA-1 Fingerprint
1. Buka: https://console.firebase.google.com/
2. Project: **luarsekolah-project**
3. Settings (⚙️) > **Project settings**
4. Scroll ke **"Your apps"** > Klik **Android app**
5. Di **"SHA certificate fingerprints"**, pastikan ada:
   ```
   4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf
   ```
6. Jika tidak ada, klik **"Add fingerprint"** dan tambahkan
7. **Klik Save**

#### B. Download Ulang google-services.json
1. Di halaman yang sama (Project settings > Your apps > Android app)
2. Klik **"Download google-services.json"**
3. **Replace** file `android/app/google-services.json` dengan file baru
4. **VERIFIKASI** bahwa file baru berisi `oauth_client` array (tidak kosong)

#### C. Enable Google Sign-In Method
1. Firebase Console > **Authentication** > **Sign-in method**
2. Cari **Google** di daftar
3. **Klik Google**
4. Toggle **Enable** menjadi ON
5. Pilih **Support email** (pilih email project Anda)
6. **Klik Save**

### 2. Verifikasi di Google Cloud Console

1. Buka: https://console.cloud.google.com/
2. Pilih project: **luarsekolah-project**
3. Navigate ke **APIs & Services** > **Credentials**
4. Cari **OAuth 2.0 Client IDs**
5. Pastikan ada client untuk **Android** dengan:
   - Package name: `com.example.luarsekolah_app`
   - SHA-1: `4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf`

### 3. Enable Required APIs

1. Google Cloud Console > **APIs & Services** > **Library**
2. Cari dan pastikan sudah di-enable:
   - ✅ **Google Sign-In API**
   - ✅ **Identity Toolkit API**

### 4. UNINSTALL APLIKASI (PENTING!)

**SANGAT PENTING**: Aplikasi HARUS di-uninstall sebelum install ulang.

```bash
# Uninstall aplikasi dari emulator/device
adb uninstall com.example.luarsekolah_app
```

Atau uninstall manual dari emulator/device.

### 5. Clean Build

```bash
cd /home/server/project/luar_sekolah_app/luarsekolah_app
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get
```

### 6. Install Ulang

```bash
flutter run
```

### 7. TUNGGU 5-10 MENIT

**PENTING**: Setelah melakukan perubahan di Firebase Console, tunggu 5-10 menit agar perubahan propagate.

## 🔍 Verifikasi Konfigurasi

### Cek google-services.json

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

**PENTING**: Array `oauth_client` **TIDAK BOLEH KOSONG** `[]`

### Cek Package Name

File `android/app/build.gradle.kts` harus memiliki:
```kotlin
applicationId = "com.example.luarsekolah_app"
```

Harus sama persis dengan package name di Firebase Console.

## 🚨 Jika Masih Error Setelah Semua Langkah

### Opsi 1: Buat OAuth Client Manual di Google Cloud Console

1. Google Cloud Console > **APIs & Services** > **Credentials**
2. Klik **+ CREATE CREDENTIALS** > **OAuth client ID**
3. Application type: **Android**
4. Name: `luarsekolah-app-android`
5. Package name: `com.example.luarsekolah_app`
6. SHA-1: `4c:88:53:05:19:f0:5a:a8:64:cf:19:27:45:41:c4:f9:1f:eb:36:bf`
7. Klik **Create**
8. Download ulang `google-services.json` dari Firebase Console
9. Replace file dan rebuild aplikasi

### Opsi 2: Cek OAuth Consent Screen

1. Google Cloud Console > **APIs & Services** > **OAuth consent screen**
2. Pastikan consent screen sudah dikonfigurasi
3. User type: **External** atau **Internal** (sesuai kebutuhan)
4. Pastikan semua field required sudah diisi

### Opsi 3: Reset dan Setup Ulang

Jika semua langkah di atas sudah dilakukan dan masih error:

1. Hapus Android app dari Firebase Console
2. Tambahkan Android app baru dengan package name yang sama
3. Tambahkan SHA-1 fingerprint
4. Download `google-services.json` baru
5. Replace file
6. Enable Google Sign-In method
7. Uninstall dan install ulang aplikasi

## 📝 Checklist Final

Sebelum test ulang, pastikan:

- [ ] SHA-1 fingerprint sudah ditambahkan di Firebase Console
- [ ] `google-services.json` sudah di-download ulang dan di-replace
- [ ] `oauth_client` array di `google-services.json` tidak kosong
- [ ] Google Sign-In method sudah di-enable di Firebase Authentication
- [ ] OAuth client sudah ada di Google Cloud Console
- [ ] Google Sign-In API dan Identity Toolkit API sudah di-enable
- [ ] Aplikasi sudah di-uninstall dari emulator/device
- [ ] Build cache sudah di-clean (`flutter clean`)
- [ ] Sudah menunggu 5-10 menit setelah perubahan di Firebase Console
- [ ] Package name sama persis di semua tempat

## ⏰ Timeline

Setelah melakukan semua langkah:
1. **Tunggu 5-10 menit** untuk perubahan propagate
2. **Uninstall** aplikasi
3. **Clean build** (`flutter clean`)
4. **Install ulang** (`flutter run`)
5. **Test** Google Sign-In

Jika masih error setelah semua langkah dan menunggu, kemungkinan ada masalah dengan:
- Keystore yang digunakan
- OAuth consent screen configuration
- Project permissions di Google Cloud Console

