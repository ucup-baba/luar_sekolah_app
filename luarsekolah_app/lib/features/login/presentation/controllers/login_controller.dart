import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/login/domain/usecases/login_user.dart'; // Import Use Case
import 'package:luarsekolah_app/app_pages.dart';

class LoginController extends GetxController {
  // 1. Ambil service
  final LoginUserUseCase loginUserUseCase = Get.find(); // (PAKAI INI)

  // 2. Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // 3. State UI
  final isPasswordVisible = false.obs;
  final isCaptchaChecked = false.obs;
  final isFormValid = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Tambahkan listener untuk validasi tombol
    emailController.addListener(checkFormValidity);
    passwordController.addListener(checkFormValidity);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // Aksi UI
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleCaptcha(bool? value) {
    isCaptchaChecked.value = value ?? false;
    checkFormValidity();
  }

  // Validasi Tombol
  void checkFormValidity() {
    final isEmailValid = GetUtils.isEmail(emailController.text);
    final isPasswordValid = passwordController.text.isNotEmpty;
    isFormValid.value =
        isEmailValid && isPasswordValid && isCaptchaChecked.value;
  }

  // Navigasi
  void goToRegister() {
    // Pindah ke halaman register (ganti, jangan tumpuk)
    Get.offNamed('/register');
  }

  void forgotPassword() {
    Get.snackbar(
      'Fitur',
      'Halaman Lupa Password belum dibuat.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Aksi Utama: Login
  void login() async {
    if (!isFormValid.value) return;

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      await loginUserUseCase(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      Get.back();
      Get.offAllNamed(AppRoutes.HOME);
    } catch (e) {
      Get.back();
      await Future.delayed(const Duration(milliseconds: 100));
      Get.snackbar(
        "Login Gagal",
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
