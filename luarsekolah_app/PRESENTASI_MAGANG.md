---
marp: true
html: true
theme: default
paginate: true
backgroundColor: #1a1a2e
color: #df4b4bff
style: |
  section {
    font-family: 'Segoe UI', sans-serif;
  }
  h1 {
    color: #667EEA;
  }
  h2 {
    color: #764BA2;
  }
  code {
    background: #2d2d44;
  }
  table {
    font-size: 0.8em;
  }
  section.lead h1 {
    color: #ffffffff;
    text-align: center;
  }
  section.lead {
    background: linear-gradient(135deg, #667EEA 0%, #764BA2 100%);
  }
---

<!-- _class: lead -->

# 📱 LuarSekolah App
## Mobile Learning Platform

**Proyek Magang**

---

# 📋 Agenda Presentasi

1. 🎯 **Introduction** - Pengantar & Tujuan
2. ✨ **Features Overview** - Demo Fitur Utama
3. 🏗️ **Technical Implementation** - Arsitektur & Teknologi
4. 🔧 **Challenges & Solutions** - Tantangan & Solusi
5. 📚 **Learning Outcomes** - Skill yang Dikembangkan
6. 🚀 **Future Improvements** - Rencana Pengembangan

---

<!-- _class: lead -->

# 1. Introduction
## Pengantar Aplikasi

---

# Latar Belakang

### Mengapa Aplikasi Ini Dibuat?

- 📱 **Mobile Learning Trend** - Kebutuhan belajar via smartphone meningkat
- 📚 **Manajemen Kelas** - Perlu platform untuk mengelola kursus
- ✅ **Task Management** - Integrasi tugas dengan pembelajaran
- 🔔 **Reminder System** - Pengingat otomatis untuk belajar

---

# Tujuan Aplikasi

| Tujuan | Deskripsi |
|--------|-----------|
| 📚 Manajemen Kelas | Mengelola kelas pembelajaran |
| ✅ To-Do List | Manajemen tugas dengan deadline |
| 🔔 Notifikasi | Push & local notification |
| 👤 Profil | Tracking progress pembelajaran |
| 🔐 Autentikasi | Login aman dengan Firebase |

---


<!-- _class: lead -->

# 2. Features Overview
## Fitur-Fitur Utama

---

# 🔐 Fitur Autentikasi

- **Login** dengan Email/Password
- **Register** dengan validasi lengkap
- **Google Sign-In** untuk kemudahan
- **Email Verification** untuk keamanan
- **Logout** yang aman

![bg right:40% 80%](https://via.placeholder.com/300x500/667EEA/fff?text=Login+Screen)

---

# 📚 Manajemen Kelas

| Fitur | Deskripsi |
|-------|-----------|
| ➕ Tambah | Buat kelas baru dengan thumbnail |
| ✏️ Edit | Update informasi kelas |
| 🗑️ Hapus | Hapus kelas dengan konfirmasi |
| 🏷️ Kategori | Warna custom untuk kategori |
| ⭐ Rating | Penilaian kelas (0-5) |

---

# ✅ To-Do List

- 📝 **Tambah tugas** dengan deadline
- 🎨 **Kategori** dengan warna custom
- ✔️ **Tandai selesai** dengan checkbox
- 👆 **Swipe to delete** untuk hapus cepat
- 📅 **Date picker** untuk deadline

---

# 🔔 Sistem Notifikasi

```
┌─────────────────────────────────────┐
│  🔔 Firebase Cloud Messaging (FCM)  │
│     └── Push Notification           │
├─────────────────────────────────────┤
│  📱 Local Notification              │
│     └── Reminder & Alerts           │
├─────────────────────────────────────┤

```

---

# 🏠 Beranda & Profil

<div style="display: flex; gap: 40px;">

<div>

### Beranda
- 🖼️ Banner Slider
- 📂 Program Populer
- 📚 Rekomendasi Kelas

</div>

<div>

### Profil
- 👤 Info Pengguna
- 📊 Progress Belajar
- 📚 Enrolled Courses

</div>

</div>

---

<!-- _class: lead -->

# 3. Technical Implementation
## Arsitektur & Teknologi

---

# Clean Architecture

```
lib/
├── core/
│   └── services/          # Auth, FCM, Notification
│
├── features/
│   └── [feature]/
│       ├── data/          # Repository Impl, DataSource
│       ├── domain/        # Entities, UseCases, Repo Interface
│       └── presentation/  # Controllers, Screens, Widgets
│
└── main.dart
```

---

# 3-Layer Architecture

```
┌─────────────────────────────────────────────────┐
│              PRESENTATION LAYER                  │
│    Controllers  │  Screens  │  Widgets          │
├─────────────────────────────────────────────────┤
│                DOMAIN LAYER                      │
│    Entities  │  Use Cases  │  Repository (I)    │
├─────────────────────────────────────────────────┤
│                 DATA LAYER                       │
│    Repository Impl  │  Data Sources             │
└─────────────────────────────────────────────────┘
```

---

# State Management: GetX

```dart
// Reactive State
final count = 0.obs;

// Dependency Injection
Get.put(MyController());
final controller = Get.find<MyController>();

// Route Management
Get.toNamed('/home');
Get.back();

// Controller
class MyController extends GetxController {
  final data = <Model>[].obs;
}
```

---

# Firebase Integration

| Service | Package | Fungsi |
|---------|---------|--------|
| 🔐 Auth | `firebase_auth` | Login, Register, Verify |
| 📨 FCM | `firebase_messaging` | Push Notification |
| 🔑 Google | `google_sign_in` | OAuth Login |

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

---

# Tech Stack

<div style="display: flex; gap: 20px; flex-wrap: wrap;">

| Framework | Version |
|-----------|---------|
| Flutter | 3.x |
| Dart | 3.x |

| State | Storage |
|-------|---------|
| GetX 4.7.2 | GetStorage 2.1.1 |

| Firebase | Notification |
|----------|--------------|
| Auth 5.5.2 | FCM 15.2.5 |

</div>

---


# Demo Aplikasi
## Record Demo

<iframe
  src="https://drive.google.com/file/d/1JBXeMoh_fnViuNSoW4q7W1jS68g2JSoj/view?usp=sharing"
  width="800"
  height="450">
</iframe>

<p style="font-size:14px">
Jika video tidak tampil:  
<a href="https://drive.google.com/file/d/1JBXeMoh_fnViuNSoW4q7W1jS68g2JSoj/view?usp=sharing">Klik untuk membuka di browser</a>
</p>

---

# User Flow

```
┌──────────┐    ┌──────────┐    ┌──────────┐
│  Splash  │ →  │  Login/  │ →  │  Email   │
│  Screen  │    │ Register │    │  Verify  │
└──────────┘    └──────────┘    └──────────┘
                                     ↓
┌──────────┐    ┌──────────┐    ┌──────────┐
│  Akun    │ ←  │  To-Do   │ ←  │  Beranda │
│   Tab    │    │   Tab    │    │   Tab    │
└──────────┘    └──────────┘    └──────────┘
      ↓              ↓
┌──────────┐    ┌──────────┐
│  Kelas   │    │  Add     │
│   Tab    │ →  │  Task    │
└──────────┘    └──────────┘
```

---

<!-- _class: lead -->

# Terima Kasih

---


*LuarSekolah App - Mobile Learning Platform*
