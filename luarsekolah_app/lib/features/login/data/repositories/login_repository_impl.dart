import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/features/login/domain/repositories/login_repository.dart';

class LoginRepositoryImpl implements LoginRepository {
  final _storage = GetStorage();

  @override
  Future<void> login({required String email, required String password}) async {
    // Simulasi loading
    await Future.delayed(Duration(seconds: 2));

    // 1. Ambil data yang disimpan oleh RegisterRepository
    // (Pastikan key-nya sama persis dengan yang ada di Register)
    final String? storedEmail = _storage.read('registered_email');
    final String? storedPassword = _storage.read('registered_password');

    // 2. Cek apakah ada data
    if (storedEmail == null) {
      throw Exception('Belum ada akun yang terdaftar. Silakan daftar dulu.');
    }

    // 3. Cek kecocokan
    if (email != storedEmail || password != storedPassword) {
      throw Exception('Email atau Password salah.');
    }

    // 4. Sukses
    print('Login Repository: Berhasil login sebagai $storedEmail');

    // (Opsional) Simpan status login
    await _storage.write('is_logged_in', true);
  }
}
