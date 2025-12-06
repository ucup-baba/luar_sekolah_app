import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VerificationController extends GetxController {
  final email = ''.obs;
  final isLoading = false.obs;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void onInit() {
    super.onInit();
    // Ambil email yang dilempar dari halaman register
    email.value = Get.arguments as String? ?? 'email.anda@error.com';
  }

  Future<void> resendVerification() async {
    if (isLoading.value) return;
    
    try {
      isLoading.value = true;
      
      // Get current user and send verification email
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        debugPrint('Verification email sent to ${email.value}');
        
        Get.snackbar(
          'Terkirim',
          'Email verifikasi baru telah dikirim ke ${email.value}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
      } else if (user == null) {
        Get.snackbar(
          'Error',
          'Tidak ada pengguna yang login. Silakan daftar ulang.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Info',
          'Email Anda sudah terverifikasi.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blue,
          colorText: Colors.white,
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      Get.snackbar(
        'Gagal',
        e.message ?? 'Gagal mengirim email verifikasi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Error sending verification: $e');
      Get.snackbar(
        'Gagal',
        'Terjadi kesalahan. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() {
    // Gunakan 'offAllNamed' agar stack bersih & user tidak bisa back
    Get.offAllNamed('/login');
  }
}
