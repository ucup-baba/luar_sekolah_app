import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/features/profile/domain/entities/user_model.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final _storage = GetStorage();

  @override
  Future<UserModel> getUser() async {
    // Membaca data dari storage (menggunakan key yang sama dengan UserService lama)
    // agar data yang sudah tersimpan tidak hilang.
    return UserModel(
      name: _storage.read('name') ?? '',
      email: _storage.read('email') ?? '',
      // Mapping key lama 'tanggalLahir' ke field baru 'dateOfBirth'
      dateOfBirth: _storage.read('tanggalLahir') ?? '',
      gender: _storage.read('jenisKelamin') ?? '',
      jobStatus: _storage.read('statusPekerjaan') ?? '',
      address: _storage.read('alamat') ?? '',
      profileImagePath: _storage.read('profileImagePath') ?? '',
    );
  }

  @override
  Future<void> updateUser(UserModel user) async {
    // Menyimpan data ke storage
    await _storage.write('name', user.name);
    await _storage.write('email', user.email);
    await _storage.write('tanggalLahir', user.dateOfBirth);
    await _storage.write('jenisKelamin', user.gender);
    await _storage.write('statusPekerjaan', user.jobStatus);
    await _storage.write('alamat', user.address);
    // Foto profil dihandle terpisah
  }

  @override
  Future<void> updateProfileImage(String path) async {
    await _storage.write('profileImagePath', path);
  }

  @override
  Future<void> deleteProfileImage() async {
    await _storage.remove('profileImagePath');
  }
}
