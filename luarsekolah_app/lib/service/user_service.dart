// lib/service/user_service.dart

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';

class UserService extends GetxService {
  final _storage = GetStorage(); // Inisialisasi GetStorage

  // Buat variabel reaktif (.obs) untuk data pengguna
  // Kita beri nilai awal dari data yang tersimpan di storage
  final name = ''.obs;
  final email = ''.obs;
  final tanggalLahir = ''.obs;
  final jenisKelamin = ''.obs;
  final statusPekerjaan = ''.obs;
  final alamat = ''.obs;
  final profileImagePath = ''.obs;
  final myClassProgress = <String, double>{}.obs; // id kelas : progress

  @override
  void onInit() {
    super.onInit();
    // Muat data dari storage saat service dimulai
    loadUserData();
  }

  void loadUserData() {
    name.value = _storage.read('name') ?? '';
    email.value = _storage.read('email') ?? '';
    tanggalLahir.value = _storage.read('tanggalLahir') ?? '';
    jenisKelamin.value = _storage.read('jenisKelamin') ?? '';
    statusPekerjaan.value = _storage.read('statusPekerjaan') ?? '';
    alamat.value = _storage.read('alamat') ?? '';
    profileImagePath.value = _storage.read('profile_image_path') ?? '';
    // Muat data myClassProgress jika ada
    final storedMap =
        _storage.read<Map<String, dynamic>>('myClassProgress') ?? {};
    myClassProgress.value = storedMap.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );
  }

  Future<void> _saveProgressToStorage() async {
    await _storage.write('myClassProgress', myClassProgress);
  }

  // --- BARU: Fungsi untuk "Membeli" Kelas ---
  Future<void> buyClass(String classId) async {
    if (myClassProgress.containsKey(classId)) {
      // Jika sudah punya
      Get.snackbar(
        "Gagal",
        "Anda sudah memiliki kelas ini.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } else {
      // Tambahkan ke map dengan progres 0.0
      myClassProgress[classId] = 0.0;
      await _saveProgressToStorage();
      Get.snackbar(
        "Berhasil!",
        "Kelas berhasil ditambahkan ke Kelasku.",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  // --- BARU: Fungsi untuk Update Progres (dari slider) ---
  Future<void> updateProgress(String classId, double newProgress) async {
    if (myClassProgress.containsKey(classId)) {
      myClassProgress[classId] = newProgress;
      await _saveProgressToStorage();
    }
  }

  // Fungsi untuk menyimpan data dari Halaman Akun
  Future<void> saveProfile({
    required String newName,
    required String newTglLahir,
    required String newGender,
    required String newPekerjaan,
    required String newAlamat,
  }) async {
    // Simpan ke variabel reaktif
    name.value = newName;
    tanggalLahir.value = newTglLahir;
    jenisKelamin.value = newGender;
    statusPekerjaan.value = newPekerjaan;
    alamat.value = newAlamat;

    // Simpan ke storage lokal
    await _storage.write('name', newName);
    await _storage.write('tanggalLahir', newTglLahir);
    await _storage.write('jenisKelamin', newGender);
    await _storage.write('statusPekerjaan', newPekerjaan);
    await _storage.write('alamat', newAlamat);
  }

  // Fungsi khusus untuk menyimpan data saat registrasi
  Future<void> saveRegistrationData({
    required String regName,
    required String regEmail,
  }) async {
    name.value = regName;
    email.value = regEmail;
    await _storage.write('name', regName);
    await _storage.write('email', regEmail);
  }

  // Fungsi untuk menyimpan path gambar profil
  Future<void> saveProfileImagePath(String path) async {
    profileImagePath.value = path;
    await _storage.write('profile_image_path', path);
  }

  // Fungsi untuk delete path gambar profil
  Future<void> deleteProfileImagePath() async {
    profileImagePath.value = '';
    await _storage.remove('profile_image_path');
  }

  Future<void> saveProfileImage(String path) async {
    profileImagePath.value = path;
    await _storage.write('profileImagePath', path);
  }

  Future<void> deleteProfileImage() async {
    profileImagePath.value = '';
    await _storage.remove('profileImagePath');
  }
}
