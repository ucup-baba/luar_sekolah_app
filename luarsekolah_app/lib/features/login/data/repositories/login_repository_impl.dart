import 'package:firebase_auth/firebase_auth.dart'; // <-- Import Firebase
import 'package:luarsekolah_app/features/login/domain/repositories/login_repository.dart';

class LoginRepositoryImpl implements LoginRepository {
  // 1. Panggil Firebase
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  Future<void> login({required String email, required String password}) async {
    // Simulasi loading
    await Future.delayed(Duration(seconds: 2));

    // 2. Ganti logika GetStorage dengan Firebase
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Login Firebase Berhasil: $email');
    } on FirebaseAuthException catch (e) {
      // 3. Tangani error login
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        throw Exception('Email atau Password salah.');
      } else {
        throw Exception(e.message ?? 'Gagal melakukan login.');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
