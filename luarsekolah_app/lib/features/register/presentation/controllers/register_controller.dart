import 'package:flutter/material.dart';
import 'package:get/get.dart';

// --- IMPORT PROFIL USE CASES ---
import 'package:luarsekolah_app/features/profile/domain/entities/user_model.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/get_user.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_user.dart';
// --- IMPORT REGISTER USE CASE ---
import 'package:luarsekolah_app/features/register/domain/usecases/register_user.dart';

class RegistrationController extends GetxController {
  // --- 1. GANTI SERVICE DENGAN USE CASE ---
  final RegisterUserUseCase registerUserUseCase = Get.find();
  final GetUserUseCase getUserUseCase = Get.find();
  final UpdateUserUseCase updateUserUseCase = Get.find();

  // (Semua TextEditingControllers & state .obs Anda tetap sama)
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final whatsappController = TextEditingController();
  final passwordController = TextEditingController();
  final isPasswordVisible = false.obs;
  final isCaptchaChecked = false.obs;
  final isWhatsappStartsWith62 = false.obs;
  final isWhatsappMin10Digits = false.obs;
  final hasMin8Chars = false.obs;
  final hasUppercase = false.obs;
  final hasNumber = false.obs;
  final hasSymbol = false.obs;
  final isFormValid = false.obs;
  final nameFocusNode = FocusNode();
  final emailFocusNode = FocusNode();
  final whatsappFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();
  final isNameCriteriaVisible = false.obs;
  final isWhatsappCriteriaVisible = false.obs;
  final isPasswordCriteriaVisible = false.obs;
  final hasNameBeenTouched = false.obs;
  final hasEmailBeenTouched = false.obs;
  final hasWhatsappBeenTouched = false.obs;
  final hasPasswordBeenTouched = false.obs;
  final isNameMin3Chars = false.obs;
  final isEmailValid = false.obs;
  bool get isNameValid => isNameMin3Chars.value;
  bool get isWhatsappValid =>
      isWhatsappStartsWith62.value && isWhatsappMin10Digits.value;
  bool get isPasswordValid =>
      hasMin8Chars.value &&
      hasUppercase.value &&
      hasNumber.value &&
      hasSymbol.value;

  // (Semua fungsi onInit, onClose, validasi, dll. tetap sama)
  @override
  void onInit() {
    super.onInit();
    nameController.addListener(validateName);
    emailController.addListener(validateEmail);
    whatsappController.addListener(validateWhatsapp);
    passwordController.addListener(validatePassword);
    nameFocusNode.addListener(() {
      isNameCriteriaVisible.value = nameFocusNode.hasFocus;
      if (!nameFocusNode.hasFocus) {
        hasNameBeenTouched.value = true;
      }
    });
    emailFocusNode.addListener(() {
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
    nameController.dispose();
    emailController.dispose();
    whatsappController.dispose();
    passwordController.dispose();
    nameFocusNode.dispose();
    emailFocusNode.dispose();
    whatsappFocusNode.dispose();
    passwordFocusNode.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleCaptcha(bool? value) {
    isCaptchaChecked.value = value ?? false;
    checkFormValidity();
  }

  void validateName() {
    hasNameBeenTouched.value = true;
    final name = nameController.text;
    isNameMin3Chars.value = name.length >= 3;
    checkFormValidity();
  }

  void validateEmail() {
    hasEmailBeenTouched.value = true;
    isEmailValid.value = GetUtils.isEmail(emailController.text);
    checkFormValidity();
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
    hasSymbol.value = pass.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'));
    checkFormValidity();
  }

  void checkFormValidity() {
    isFormValid.value =
        isNameValid &&
        isEmailValid.value &&
        isWhatsappValid &&
        isPasswordValid &&
        isCaptchaChecked.value;
  }

  // --- 2. MODIFIKASI FUNGSI REGISTER ---
  void register() async {
    if (!isFormValid.value) {
      Get.snackbar(
        "Gagal",
        "Harap periksa kembali semua isian Anda.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // 1. Panggil Register Use Case (Menyimpan email/pass ke 'dummy' storage)
      await registerUserUseCase(
        name: nameController.text,
        email: emailController.text,
        whatsapp: whatsappController.text,
        password: passwordController.text,
      );

      // 2. Panggil Profile Use Case (Menyimpan nama/email ke 'profil' user)
      final currentUser = await getUserUseCase();

      // Update datanya dengan info dari form
      currentUser.name = nameController.text;
      currentUser.email = emailController.text;

      // Simpan ke profil
      await updateUserUseCase(currentUser);

      if (Get.isDialogOpen ?? false) Get.back();

      Get.snackbar(
        "Pendaftaran Berhasil!",
        "Silakan cek email Anda untuk verifikasi.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );

      await Future.delayed(Duration(seconds: 2));

      Get.offNamed(
        '/verification', // Pastikan rute ini ada di app_pages.dart
        arguments: emailController.text,
      );
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      Get.snackbar(
        "Registrasi Gagal",
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );
    }
  }

  // Google Sign-In untuk Register
  void registerWithGoogle() async {
    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Panggil Use Case untuk Google Sign-In
      await registerUserUseCase.registerWithGoogle();

      if (Get.isDialogOpen ?? false) Get.back();

      Get.snackbar(
        "Pendaftaran Berhasil!",
        "Akun Anda telah berhasil didaftarkan dengan Google.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );

      await Future.delayed(Duration(seconds: 2));

      // Navigasi ke Home
      Get.offAllNamed('/home');
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();

      Get.snackbar(
        "Registrasi Gagal",
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );
    }
  }

  void goToLogin() {
    Get.offNamed('/login'); // Pastikan rute ini ada di app_pages.dart
  }
}
