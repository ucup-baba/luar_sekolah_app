import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/service/auth_service.dart'; // Sesuaikan path

class LoginController extends GetxController {
  // 1. Ambil service
  final AuthService _authService = Get.find();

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
    // Validasi sudah ditangani oleh state tombol,
    // jadi kita bisa langsung panggil service.
    if (!isFormValid.value) return;

    try {
      // Tampilkan loading
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Panggil service
      await _authService.login(
        email: emailController.text,
        password: passwordController.text,
      );

      // Tutup loading
      if (Get.isDialogOpen ?? false) Get.back();

      // Sukses! Arahkan ke Halaman Utama (Asumsi ada '/home')
      // Kita pakai offAllNamed agar user tidak bisa 'back' ke login/splash
      Get.offAllNamed('/home');
    } catch (e) {
      // Tangkap error dari service (cth: password salah)
      if (Get.isDialogOpen ?? false) Get.back();

      Get.snackbar(
        "Login Gagal",
        e.toString().replaceAll('Exception: ', ''), // Hapus "Exception: "
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );
    }
  }
}
