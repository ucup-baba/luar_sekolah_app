import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- Import Firebase
import 'package:luarsekolah_app/features/login/domain/repositories/login_repository.dart';
import 'package:luarsekolah_app/core/services/auth_service.dart'; // <-- Import shared auth service

class LoginRepositoryImpl implements LoginRepository {
  // 1. Use shared auth service for better performance
  final AuthService _authService = AuthService();

  @override
  Future<void> login({required String email, required String password}) async {
    // Use shared auth service for email/password login
    try {
      await _authService.signInWithEmailAndPassword(email, password);
      debugPrint('Login Firebase Berhasil: $email');
    } on FirebaseAuthException catch (e) {
      // Handle login errors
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
      debugPrint('LoginRepositoryImpl: Starting Google Sign-In...');
      // Use shared auth service for optimized Google sign-in with timeout
      await _authService.signInWithGoogle();
      debugPrint('LoginRepositoryImpl: Google Sign-In completed successfully');
      debugPrint('Login dengan Google berhasil');
    } on FirebaseAuthException catch (e) {
      debugPrint('LoginRepositoryImpl: FirebaseAuthException: ${e.code} - ${e.message}');
      throw Exception(e.message ?? 'Gagal login dengan Google.');
    } catch (e, stackTrace) {
      debugPrint('LoginRepositoryImpl: Exception during Google Sign-In: $e');
      debugPrint('LoginRepositoryImpl: Stack trace: $stackTrace');
      throw Exception(e.toString());
    }
  }
}
