import 'package:get/get.dart';

class VerificationController extends GetxController {
  final email = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Ambil email yang dilempar dari halaman register
    email.value = Get.arguments as String? ?? 'email.anda@error.com';
  }

  void resendVerification() {
    // TODO: Panggil AuthService untuk kirim ulang
    print('Kirim ulang verifikasi ke ${email.value}');
    Get.snackbar(
      'Terkirim',
      'Email verifikasi baru telah dikirim.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void goToLogin() {
    // Asumsi halaman login ada di '/login'
    // Gunakan 'offAllNamed' agar stack bersih & user tidak bisa back
    Get.offAllNamed('/login');
  }
}
