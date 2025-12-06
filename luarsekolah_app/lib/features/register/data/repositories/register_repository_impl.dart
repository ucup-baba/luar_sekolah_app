import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- Import Firebase
import 'package:luarsekolah_app/features/register/domain/repositories/register_repository.dart';
import 'package:luarsekolah_app/core/services/auth_service.dart'; // <-- Import shared auth service

class RegisterRepositoryImpl implements RegisterRepository {
  // 1. Use shared auth service for better performance
  final AuthService _authService = AuthService();

  @override
  Future<void> register({
    required String name,
    required String email,
    required String whatsapp,
    required String password,
  }) async {
    // Use shared auth service for registration
    try {
      // Create user with Firebase
      final userCredential = await _authService.createUserWithEmailAndPassword(
        email,
        password,
      );

      // Update display name
      await userCredential.user?.updateDisplayName(name);

      debugPrint('Registrasi Firebase Berhasil: ${userCredential.user?.uid}');
    } on FirebaseAuthException catch (e) {
      // Handle registration errors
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
      // Use shared auth service for optimized Google sign-in with timeout
      await _authService.signInWithGoogle();
      debugPrint('Registrasi dengan Google berhasil');
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Gagal registrasi dengan Google.');
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
