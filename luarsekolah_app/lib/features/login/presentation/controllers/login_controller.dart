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

  // Aksi Google Sign-In
  void loginWithGoogle() async {
    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Panggil Use Case untuk Google Sign-In
      await loginUserUseCase.loginWithGoogle();

      if (Get.isDialogOpen ?? false) Get.back();

      // Navigasi ke Home
      Get.offAllNamed(AppRoutes.HOME);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();

      Get.snackbar(
        "Login Gagal",
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );
    }
  }

  // Aksi Utama: Login
  void login() async {
    if (!isFormValid.value) return;

    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // 2. Panggil Use Case
      await loginUserUseCase(
        email: emailController.text,
        password: passwordController.text,
      );

      if (Get.isDialogOpen ?? false) Get.back();

      // 3. Navigasi ke Home (Pastikan route HOME sudah benar di AppPages)
      Get.offAllNamed(AppRoutes.HOME);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();

      Get.snackbar(
        "Login Gagal",
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );
    }
  }
}
