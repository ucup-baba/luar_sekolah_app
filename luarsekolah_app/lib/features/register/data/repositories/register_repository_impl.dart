import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/features/register/domain/repositories/register_repository.dart';

class RegisterRepositoryImpl implements RegisterRepository {
  final _storage = GetStorage();

  @override
  Future<void> register({
    required String name,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    // Simulasi loading jaringan
    await Future.delayed(Duration(seconds: 2));

    // Simulasi validasi email duplikat
    // (Kita cek apakah email yg disimpan sebelumnya sama)
    String? registeredEmail = _storage.read('registered_email');

    if (email == 'terpakai@mail.com' || email == registeredEmail) {
      throw Exception('Email ini sudah terdaftar. Coba yang lain.');
    }

    // SIMPAN DATA KE LOCAL STORAGE (Pura-puranya Database Server)
    // Data ini nanti akan dipakai oleh modul Login untuk verifikasi
    await _storage.write('registered_email', email);
    await _storage.write('registered_password', password);
    await _storage.write('registered_name', name);

    print('Registrasi Berhasil di Repository: $email');
  }
}
