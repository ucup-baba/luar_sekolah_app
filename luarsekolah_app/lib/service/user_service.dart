// lib/service/user_service.dart

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:io';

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