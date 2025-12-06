# Cara Mendapatkan SHA-1 Fingerprint untuk Google Sign-In

## ⚡ CARA TERMUDAH (Tanpa Install Apapun)

### Langsung di Firebase Console:

1. **Buka Firebase Console**: https://console.firebase.google.com/
2. **Login** dengan akun Google Anda
3. **Pilih project**: `luarsekolah-project`
4. **Klik ikon Settings (⚙️)** di kiri atas > **Project settings**
5. **Scroll ke bawah** ke bagian **"Your apps"**
6. **Klik Android app** yang sudah terdaftar
7. Di bagian **"SHA certificate fingerprints"**:
   - Jika sudah ada SHA-1, **copy** SHA-1 tersebut
   - Jika belum ada, **klik "Add fingerprint"** dan biarkan kosong (Firebase akan otomatis generate)
8. **Klik Save**

**Catatan**: Firebase Console akan otomatis men-generate SHA-1 untuk debug keystore jika Anda klik "Add fingerprint" tanpa mengisi.

---

## 🔧 CARA ALTERNATIF 1: Install keytool

Jalankan perintah berikut di terminal:

```bash
sudo apt install openjdk-17-jre-headless
```

Setelah install, jalankan:

```bash
cd /home/server/project/luar_sekolah_app/luarsekolah_app
./get_sha1.sh
```

Atau langsung:

```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep -A 5 "SHA1:"
```

---

## 🔧 CARA ALTERNATIF 2: Menggunakan Gradle

Jika Anda menggunakan Android Studio:

1. Buka project di Android Studio
2. Buka **Gradle panel** (di kanan)
3. Navigate ke: **android** > **Tasks** > **android** > **signingReport**
4. **Double-click** `signingReport`
5. Lihat output di **Run** panel, cari **SHA1:**

Atau dari terminal (jika Gradle sudah terinstall):

```bash
cd /home/server/project/luar_sekolah_app/luarsekolah_app/android
./gradlew signingReport
```

Lihat output untuk **SHA1:** di bagian **Variant: debug**

---

## ✅ Setelah Mendapatkan SHA-1

1. **Tambahkan SHA-1 ke Firebase Console** (jika belum):
   - Firebase Console > Project Settings > Your Apps > Android App
   - Klik "Add fingerprint"
   - Paste SHA-1
   - Save

2. **Download ulang google-services.json**:
   - Di halaman yang sama, klik **"Download google-services.json"**
   - Replace file `android/app/google-services.json` dengan file baru

3. **Enable Google Sign-In**:
   - Firebase Console > **Authentication** > **Sign-in method**
   - Pastikan **Google** sudah di-enable
   - Jika belum, klik **Google** > Enable > Save

4. **Rebuild aplikasi**:
   ```bash
   cd /home/server/project/luar_sekolah_app/luarsekolah_app
   flutter clean
   flutter pub get
   flutter run
   ```

---

## 🚨 Troubleshooting

**Jika masih error setelah setup:**

1. **Tunggu 5-10 menit**: Perubahan di Firebase Console perlu waktu untuk propagate
2. **Uninstall app**: Uninstall aplikasi dari emulator/device, lalu install ulang
3. **Cek package name**: Pastikan package name di `android/app/build.gradle.kts` sama dengan di Firebase Console
4. **Cek google-services.json**: Pastikan file berisi `oauth_client` array (tidak kosong)

---

## 📝 Catatan Penting

- SHA-1 untuk **debug** dan **release** berbeda
- Jika ingin test di release mode, tambahkan juga SHA-1 untuk release keystore
- OAuth client akan **otomatis dibuat** oleh Firebase setelah SHA-1 ditambahkan

