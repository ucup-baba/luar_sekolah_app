# Luar Sekolah App

Aplikasi pembelajaran online berbasis Flutter dengan fitur manajemen kelas, todo list, dan sistem notifikasi.

## 📱 Fitur Utama

- **Autentikasi**: Login & Register dengan Email/Password dan Google Sign-In
- **Manajemen Kelas**: Tambah, Edit, Hapus kelas dengan kategori
- **Todo List**: Manajemen tugas harian dengan kalender
- **Profil Pengguna**: Update profil dan foto
- **Notifikasi**: 
  - Local notifications untuk reminder tugas
  - Firebase Cloud Messaging (FCM) untuk push notifications
  - Halaman daftar notifikasi dengan badge unread
- **Enrollment**: Beli dan ikuti kelas dengan tracking progress

## 🛠️ Tech Stack

- **Framework**: Flutter 3.9.2+
- **State Management**: GetX
- **Local Storage**: GetStorage
- **Firebase**: 
  - Firebase Authentication
  - Firebase Cloud Messaging
- **Notifications**: flutter_local_notifications
- **Image Picker**: image_picker
- **Calendar**: table_calendar

## 📋 Prerequisites

Sebelum menjalankan aplikasi, pastikan Anda telah menginstall:

1. **Flutter SDK** (3.9.2 atau lebih baru)
   ```bash
   flutter --version
   ```

2. **Dart SDK** (terintegrasi dengan Flutter)

3. **Android Studio** atau **VS Code** dengan Flutter extension

4. **Android SDK** (untuk Android development)
   - Minimum SDK: 21
   - Target SDK: 34

5. **Java JDK 11** atau lebih baru

6. **Firebase Account** (untuk Authentication & Cloud Messaging)

## 🚀 Cara Menjalankan Aplikasi

### 1. Clone Repository

```bash
git clone <repository-url>
cd luarsekolah_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Setup Firebase

#### a. Buat Project Firebase

1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Klik "Add Project" dan ikuti wizard
3. Enable **Authentication** > **Sign-in method**:
   - Email/Password: Enable
   - Google: Enable (konfigurasi OAuth client)

#### b. Setup Android App

1. Di Firebase Console, klik "Add app" > Android
2. Masukkan package name: `com.example.luarsekolah_app`
3. Download `google-services.json`
4. Letakkan file di: `android/app/google-services.json`

#### c. Setup SHA-1 Fingerprint (untuk Google Sign-In)

**Untuk Debug:**
```bash
cd android
./gradlew signingReport
```

**Atau menggunakan keytool:**
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

**Untuk Release:**
```bash
keytool -list -v -keystore <path-to-your-keystore> -alias <your-key-alias>
```

5. Copy SHA-1 fingerprint dan tambahkan di Firebase Console:
   - Project Settings > Your apps > Android app > Add fingerprint

#### d. Download ulang `google-services.json`

Setelah menambahkan SHA-1, download ulang `google-services.json` dan replace yang lama.

### 4. Setup Android Configuration

File `android/app/build.gradle.kts` sudah dikonfigurasi dengan:
- Core library desugaring (untuk flutter_local_notifications)
- MultiDex enabled
- Google Services plugin

### 5. Run Aplikasi

#### Debug Mode (dengan hot reload)

```bash
# List available devices
flutter devices

# Run di emulator/device
flutter run

# Run di device spesifik
flutter run -d <device-id>
```

#### Release Mode

```bash
# Build APK
flutter build apk --release

# Build App Bundle (untuk Play Store)
flutter build appbundle --release

# APK akan tersedia di: build/app/outputs/flutter-apk/app-release.apk
```

## 📁 Struktur Project

```
lib/
├── app_pages.dart              # Routing configuration
├── main.dart                   # Entry point aplikasi
├── core/
│   └── services/
│       ├── auth_service.dart           # Firebase Auth service
│       ├── local_notification_service.dart  # Local notifications
│       └── fcm_service.dart            # Firebase Cloud Messaging
├── features/
│   ├── login/                  # Fitur login
│   ├── register/               # Fitur registrasi
│   ├── home/                   # Home page dengan tabs
│   ├── course/                 # Manajemen kelas
│   ├── todo/                   # Todo list & kalender
│   ├── profile/                # Profil user
│   └── notification/           # Sistem notifikasi
└── firebase_options.dart       # Firebase configuration
```

## 🔧 Konfigurasi Tambahan

### Android Permissions

File `android/app/src/main/AndroidManifest.xml` sudah dikonfigurasi dengan permissions yang diperlukan:
- Internet
- Notification permissions (Android 13+)

### iOS Configuration (jika develop untuk iOS)

1. Setup iOS app di Firebase Console
2. Download `GoogleService-Info.plist`
3. Letakkan di `ios/Runner/GoogleService-Info.plist`
4. Update `ios/Podfile` jika diperlukan

## 🐛 Troubleshooting

### Error: "No Overlay widget found"
- Pastikan semua snackbar menggunakan pengecekan `Get.context != null && Get.overlayContext != null`
- Sudah diperbaiki di semua file

### Error: "PlatformException: sign_in_failed"
- Pastikan SHA-1 fingerprint sudah ditambahkan di Firebase Console
- Download ulang `google-services.json` setelah menambahkan SHA-1
- Pastikan Google Sign-In method sudah di-enable di Firebase Authentication

### Error: "Core library desugaring"
- Pastikan `android/app/build.gradle.kts` sudah dikonfigurasi dengan:
  ```kotlin
  isCoreLibraryDesugaringEnabled = true
  ```
  Dan dependency:
  ```kotlin
  coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
  ```

### Build Error: "Gradle sync failed"
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Notifikasi tidak muncul
- Pastikan permission notification sudah diberikan
- Untuk Android 13+, pastikan `requestNotificationsPermission()` sudah dipanggil
- Check log untuk error notification service

## 📝 Environment Variables

Tidak ada environment variables yang diperlukan. Semua konfigurasi menggunakan Firebase yang sudah di-setup.

## 🧪 Testing

```bash
# Run tests
flutter test

# Run dengan coverage
flutter test --coverage
```

## 📦 Build untuk Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle (untuk Play Store)
```bash
flutter build appbundle --release
```

### iOS (jika setup iOS)
```bash
flutter build ios --release
```

## 🔐 Keamanan

- **API Keys**: Jangan commit `google-services.json` atau `GoogleService-Info.plist` ke public repository
- **Keystore**: Simpan keystore file dengan aman untuk release builds
- **Firebase Rules**: Konfigurasi Firebase Security Rules sesuai kebutuhan

## 📄 License

[Tambahkan license sesuai kebutuhan]

## 👥 Contributors

[Tambahkan nama contributors]

## 📞 Support

Untuk pertanyaan atau issue, silakan buat issue di repository ini.

---

**Happy Coding! 🚀**
