import 'package:firebase_auth/firebase_auth.dart'; // <-- Import Firebase
import 'package:google_sign_in/google_sign_in.dart'; // <-- Import Google Sign-In
import 'package:luarsekolah_app/features/login/domain/repositories/login_repository.dart';

class LoginRepositoryImpl implements LoginRepository {
  // 1. Panggil Firebase
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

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

  @override
  Future<void> loginWithGoogle() async {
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

      print('Login dengan Google berhasil: ${googleUser.email}');
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Gagal login dengan Google.');
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
