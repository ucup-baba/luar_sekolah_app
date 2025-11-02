import 'package:get/get.dart';

class AuthService extends GetxService {
  // --- BARU: Variabel untuk "database" palsu kita ---
  String? _registeredEmail;
  String? _registeredPassword;

  // Fungsi register yang akan dipanggil dari controller
  Future<void> register({
    required String name,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    print('Mencoba mendaftar dengan data: $name, $email');
    await Future.delayed(Duration(seconds: 2));

    // --- MODIFIKASI: Simulasi Email Sudah Terdaftar ---
    if (email == 'terpakai@mail.com') {
      throw Exception('Email ini sudah terdaftar. Coba yang lain.');
    }

    // --- MODIFIKASI: "Simpan" data ke database palsu kita ---
    _registeredEmail = email;
    _registeredPassword = password;

    print(
      'Pendaftaran berhasil. Email: $_registeredEmail, Pass: $_registeredPassword',
    );
  }

  // Nanti Anda bisa tambahkan method login di sini:
  Future<void> login({required String email, required String password}) async {
    print('Mencoba login dengan: $email');
    await Future.delayed(Duration(seconds: 2));

    // --- MODIFIKASI: Logika Login ---

    // 1. Cek jika belum ada yang daftar
    if (_registeredEmail == null) {
      throw Exception('Belum ada akun yang terdaftar.');
    }

    // 2. Cek jika email atau password salah
    if (email != _registeredEmail || password != _registeredPassword) {
      throw Exception('Email atau Password yang Anda masukkan salah.');
    }

    // 3. Jika lolos, login berhasil
    print('Login berhasil! Mencocokkan dengan data yang disimpan.');
  }

  // Dan method logout:
  // Future<void> logout() async { ... }
}
