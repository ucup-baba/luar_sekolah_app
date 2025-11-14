import 'package:firebase_auth/firebase_auth.dart'; // <-- Import Firebase
import 'package:luarsekolah_app/features/register/domain/repositories/register_repository.dart';

class RegisterRepositoryImpl implements RegisterRepository {
  // 1. Kita tidak perlu GetStorage, kita panggil Firebase
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  Future<void> register({
    required String name,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    // 2. Ganti logika lama dengan try-catch Firebase
    try {
      // 3. Buat user baru di Firebase
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 4. (Opsional) Simpan nama di profil Firebase
      await userCredential.user?.updateDisplayName(name);

      print('Registrasi Firebase Berhasil: ${userCredential.user?.uid}');
    } on FirebaseAuthException catch (e) {
      // 5. Tangani error dari Firebase
      if (e.code == 'weak-password') {
        throw Exception('Password yang dimasukkan terlalu lemah.');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('Email ini sudah terdaftar. Coba yang lain.');
      } else {
        throw Exception(e.message ?? 'Gagal melakukan registrasi.');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
