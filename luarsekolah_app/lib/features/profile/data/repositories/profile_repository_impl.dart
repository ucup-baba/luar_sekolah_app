import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- 1. Import
import 'package:luarsekolah_app/features/profile/domain/entities/user_model.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final _storage = GetStorage();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance; // <-- 2. Panggil

  // --- 3. Helper untuk mendapatkan ID unik user ---
  String? get _currentUserId {
    return _firebaseAuth.currentUser?.uid;
  }

  // --- 4. Helper untuk membuat kunci unik di GetStorage ---
  String _getStorageKey(String key) {
    if (_currentUserId == null) {
      // Ini seharusnya tidak terjadi jika user sudah login
      debugPrint("PERINGATAN: User tidak login saat mengakses profile.");
      return 'guest_$key'; // Kunci darurat
    }
    // Kunci unik per user, misal: 'profile_abc123_name'
    return 'profile_${_currentUserId}_$key';
  }

  @override
  Future<UserModel> getUser() async {
    // 5. Ambil data dari Firebase Auth DAN GetStorage
    final firebaseUser = _firebaseAuth.currentUser;

    return UserModel(
      name:
          _storage.read(_getStorageKey('name')) ??
          firebaseUser?.displayName ??
          '',
      email: firebaseUser?.email ?? '', // Ambil email langsung dari Firebase
      dateOfBirth: _storage.read(_getStorageKey('tanggalLahir')) ?? '',
      gender: _storage.read(_getStorageKey('jenisKelamin')) ?? '',
      jobStatus: _storage.read(_getStorageKey('statusPekerjaan')) ?? '',
      address: _storage.read(_getStorageKey('alamat')) ?? '',
      profileImagePath: _storage.read(_getStorageKey('profileImagePath')) ?? '',
    );
  }

  @override
  Future<void> updateUser(UserModel user) async {
    // 6. Simpan data ke GetStorage menggunakan kunci unik
    await _storage.write(_getStorageKey('name'), user.name);
    await _storage.write(_getStorageKey('tanggalLahir'), user.dateOfBirth);
    await _storage.write(_getStorageKey('jenisKelamin'), user.gender);
    await _storage.write(_getStorageKey('statusPekerjaan'), user.jobStatus);
    await _storage.write(_getStorageKey('alamat'), user.address);

    // (Opsional) Update juga nama di Firebase
    await _firebaseAuth.currentUser?.updateDisplayName(user.name);
  }

  @override
  Future<void> updateProfileImage(String path) async {
    await _storage.write(_getStorageKey('profileImagePath'), path);
  }

  @override
  Future<void> deleteProfileImage() async {
    await _storage.remove(_getStorageKey('profileImagePath'));
  }
}
