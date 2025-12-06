# Setup Google Sign-In untuk Android

Error code 10 (DEVELOPER_ERROR) biasanya terjadi karena OAuth client belum dikonfigurasi dengan benar di Firebase Console.

## Langkah-langkah Setup:

### 1. Dapatkan SHA-1 Fingerprint

Jalankan perintah berikut di terminal:

```bash
cd android
./gradlew signingReport
```

Atau untuk debug keystore:
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Copy SHA-1 fingerprint yang muncul (format: XX:XX:XX:...)

### 2. Tambahkan SHA-1 ke Firebase Console

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Pilih project: **luarsekolah-project**
3. Klik ikon Settings (⚙️) > **Project settings**
4. Scroll ke bagian **Your apps** > Pilih Android app
5. Klik **Add fingerprint**
6. Paste SHA-1 fingerprint yang sudah dicopy
7. Klik **Save**

### 3. Download ulang google-services.json

1. Di halaman yang sama (Project settings > Your apps)
2. Klik **Download google-services.json**
3. Replace file `android/app/google-services.json` dengan file yang baru
4. Pastikan file tersebut berisi `oauth_client` array (tidak kosong)

### 4. Verifikasi OAuth Client di Google Cloud Console

1. Buka [Google Cloud Console](https://console.cloud.google.com/)
2. Pilih project: **luarsekolah-project**
3. Navigate ke **APIs & Services** > **Credentials**
4. Pastikan ada **OAuth 2.0 Client ID** untuk Android dengan:
   - Package name: `com.example.luarsekolah_app`
   - SHA-1 fingerprint yang sudah ditambahkan

### 5. Enable Google Sign-In Method di Firebase

1. Di Firebase Console, buka **Authentication** > **Sign-in method**
2. Pastikan **Google** sudah di-enable
3. Jika belum, klik **Google** > Enable > Save

### 6. Rebuild Aplikasi

```bash
flutter clean
flutter pub get
flutter run
```

## Troubleshooting

Jika masih error setelah setup:

1. **Pastikan google-services.json terbaru**: File harus berisi `oauth_client` array dengan data OAuth client
2. **Cek package name**: Harus sama persis dengan yang ada di Firebase Console
3. **Tunggu beberapa menit**: Perubahan di Firebase Console bisa memakan waktu beberapa menit untuk propagate
4. **Clear app data**: Uninstall dan install ulang aplikasi di emulator/device

## Catatan Penting

- SHA-1 fingerprint untuk **debug** dan **release** berbeda
- Tambahkan keduanya jika ingin test di debug dan release mode
- OAuth client akan otomatis dibuat oleh Firebase saat Anda menambahkan SHA-1 fingerprint

