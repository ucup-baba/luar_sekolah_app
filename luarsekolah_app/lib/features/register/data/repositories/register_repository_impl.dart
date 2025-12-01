import 'package:firebase_auth/firebase_auth.dart'; // <-- Import Firebase
import 'package:google_sign_in/google_sign_in.dart'; // <-- Import Google Sign-In
import 'package:luarsekolah_app/features/register/domain/repositories/register_repository.dart';

class RegisterRepositoryImpl implements RegisterRepository {
  // 1. Kita tidak perlu GetStorage, kita panggil Firebase
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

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

  @override
  Future<void> registerWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception('Google Sign-In dibatalkan oleh pengguna.');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential
      await _firebaseAuth.signInWithCredential(credential);

      print('Registrasi dengan Google berhasil: ${googleUser.email}');
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Gagal registrasi dengan Google.');
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
