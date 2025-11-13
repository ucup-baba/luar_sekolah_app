import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/service/user_service.dart';
import 'package:luarsekolah_app/features/register/domain/usecases/register_user.dart'; // Import Use Case

class RegistrationController extends GetxController {
  final UserService _userService = Get.find();
  final RegisterUserUseCase registerUserUseCase = Get.find(); // (PAKAI INI)
  // 1. Controllers (Sama)
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final whatsappController = TextEditingController();
  final passwordController = TextEditingController();

  // --- MODIFIKASI: Tambahkan FocusNode untuk Nama ---
  final nameFocusNode = FocusNode();
  final emailFocusNode = FocusNode(); // Kita tambahkan juga untuk email
  final whatsappFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();

  // 2. State UI (Sama)
  final isPasswordVisible = false.obs;
  final isCaptchaChecked = false.obs;

  // --- MODIFIKASI: State Keterlihatan Kriteria ---
  final isNameCriteriaVisible = false.obs;
  // (Kita tidak butuh kriteria email, jadi tidak perlu 'isEmailCriteriaVisible')
  final isWhatsappCriteriaVisible = false.obs;
  final isPasswordCriteriaVisible = false.obs;

  // --- MODIFIKASI: State "Sudah Disentuh" ---
  final hasNameBeenTouched = false.obs;
  final hasEmailBeenTouched = false.obs;
  final hasWhatsappBeenTouched = false.obs;
  final hasPasswordBeenTouched = false.obs;

  // 3. State Validasi
  // --- BARU: Validasi Nama ---
  final isNameMin3Chars = false.obs;
  final isEmailValid = false.obs;
  // Validasi WhatsApp (Sama)
  final isWhatsappStartsWith62 = false.obs;
  final isWhatsappMin10Digits = false.obs;

  // Validasi Password (Sama)
  final hasMin8Chars = false.obs;
  final hasUppercase = false.obs;
  final hasNumber = false.obs;
  final hasSymbol = false.obs;

  // 5. State Tombol (Sama)
  final isFormValid = false.obs;

  // 6. Getters (Logika diringkas)
  // --- MODIFIKASI: Tambahkan isNameValid ---
  bool get isNameValid => isNameMin3Chars.value;
  bool get isWhatsappValid =>
      isWhatsappStartsWith62.value && isWhatsappMin10Digits.value;
  bool get isPasswordValid =>
      hasMin8Chars.value &&
      hasUppercase.value &&
      hasNumber.value &&
      hasSymbol.value;

  @override
  void onInit() {
    super.onInit();

    // Listeners untuk validasi real-time
    nameController.addListener(validateName);
    emailController.addListener(validateEmail);
    whatsappController.addListener(validateWhatsapp);
    passwordController.addListener(validatePassword);

    // --- MODIFIKASI: Tambahkan Listeners untuk FocusNode Nama & Email ---
    nameFocusNode.addListener(() {
      isNameCriteriaVisible.value = nameFocusNode.hasFocus;
      if (!nameFocusNode.hasFocus) {
        hasNameBeenTouched.value = true;
      }
    });

    emailFocusNode.addListener(() {
      // Email tidak punya kriteria, jadi hanya atur status "touched"
      if (!emailFocusNode.hasFocus) {
        hasEmailBeenTouched.value = true;
      }
    });

    whatsappFocusNode.addListener(() {
      isWhatsappCriteriaVisible.value = whatsappFocusNode.hasFocus;
      if (!whatsappFocusNode.hasFocus) {
        hasWhatsappBeenTouched.value = true;
      }
    });

    passwordFocusNode.addListener(() {
      isPasswordCriteriaVisible.value = passwordFocusNode.hasFocus;
      if (!passwordFocusNode.hasFocus) {
        hasPasswordBeenTouched.value = true;
      }
    });
  }

  @override
  void onClose() {
    // Dispose semua controller
    nameController.dispose();
    emailController.dispose();
    whatsappController.dispose();
    passwordController.dispose();

    // --- MODIFIKASI: Dispose semua FocusNodes ---
    nameFocusNode.dispose();
    emailFocusNode.dispose();
    whatsappFocusNode.dispose();
    passwordFocusNode.dispose();

    super.onClose();
  }

  // Aksi (Sama)
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleCaptcha(bool? value) {
    isCaptchaChecked.value = value ?? false;
    checkFormValidity();
  }

  // --- BARU: Fungsi Validasi Nama ---
  void validateName() {
    hasNameBeenTouched.value = true;
    final name = nameController.text;
    isNameMin3Chars.value = name.length >= 3;
    checkFormValidity();
  }

  // --- MODIFIKASI: Fungsi Validasi (Hanya update state) ---
  void validateEmail() {
    hasEmailBeenTouched.value = true;
    // --- BARU: Update state .obs-nya ---
    isEmailValid.value = GetUtils.isEmail(emailController.text);
    // ---
    checkFormValidity(); // Panggil checkFormValidity
  }

  void validateWhatsapp() {
    hasWhatsappBeenTouched.value = true;
    final number = whatsappController.text;
    isWhatsappStartsWith62.value = number.startsWith('62');
    isWhatsappMin10Digits.value = number.length >= 10;
    checkFormValidity();
  }

  void validatePassword() {
    hasPasswordBeenTouched.value = true;
    final pass = passwordController.text;
    hasMin8Chars.value = pass.length >= 8;
    hasUppercase.value = pass.contains(RegExp(r'[A-Z]'));
    hasNumber.value = pass.contains(RegExp(r'[0-9]'));
    hasSymbol.value = pass.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    checkFormValidity();
  }

  // --- MODIFIKASI: Fungsi Check Validitas Form (Gunakan Getters) ---
  void checkFormValidity() {
    isFormValid.value =
        isNameValid &&
        isEmailValid.value &&
        isWhatsappValid &&
        isPasswordValid &&
        isCaptchaChecked.value;
  }

  // --- MODIFIKASI: Fungsi Register ---
  // INI ADALAH FUNGSI PENGGANTINYA
  void register() async {
    try {
      // 1. Tampilkan dialog loading
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // 2. Panggil service (simulasi)
      await registerUserUseCase(
        name: nameController.text,
        email: emailController.text,
        whatsapp: whatsappController.text,
        password: passwordController.text,
      );
      await _userService.saveRegistrationData(
        regName: nameController.text,
        regEmail: emailController.text,
      );

      // 3. Tutup dialog loading (FIX 1)
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      // 4. Tampilkan Snackbar Berhasil
      Get.snackbar(
        "Pendaftaran Berhasil!",
        "Silakan cek email Anda untuk verifikasi.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );

      // 5. Beri jeda 2 detik
      await Future.delayed(Duration(seconds: 2));

      // 6. Pindah ke halaman verifikasi
      Get.offNamed(
        '/verification',
        arguments: emailController.text, // Kirim email ke halaman verifikasi
      );
    } catch (e) {
      // 7. Blok CATCH jika terjadi error

      // 8. Tutup dialog loading (FIX 2)
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }

      // 9. Tampilkan snackbar error (FIX 3 - Pengaman ekstra)
      Get.snackbar(
        "Registrasi Gagal",
        e?.toString() ??
            "Terjadi error tidak diketahui", // Ditambah pengaman null
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );
    }
  }

  void goToLogin() {
    Get.offNamed('/login');
  }
}
