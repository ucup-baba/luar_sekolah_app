import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/register/presentation/controllers/register_controller.dart';

class RegistrationPage extends GetView<RegistrationController> {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF667EEA),
              Color(0xFF764BA2),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 20),

                  // Header
                  _buildHeader(),

                  SizedBox(height: 32),

                  // Registration Card
                  _buildRegistrationCard(),

                  SizedBox(height: 24),

                  // Login Link
                  _buildLoginLink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.person_add,
            size: 60,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 24),
        Text(
          'Bergabung dengan Luarsekolah',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8),
        Text(
          'Buat akun untuk mulai belajar',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withValues(alpha: 0.9),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildRegistrationCard() {
    return Container(
      padding: EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Google Button
          _buildGoogleButton(),
          SizedBox(height: 24),

          // Divider
          _buildDivider(),
          SizedBox(height: 24),

          // Form Fields
          _buildNameField(),
          SizedBox(height: 16),

          _buildEmailField(),
          SizedBox(height: 16),

          _buildWhatsappField(),
          SizedBox(height: 16),

          _buildPasswordField(),
          SizedBox(height: 16),

          // CAPTCHA
          _buildCaptchaRow(),
          SizedBox(height: 24),

          // Terms
          _buildTermsText(),
          SizedBox(height: 24),

          // Register Button
          _buildRegisterButton(),
        ],
      ),
    );
  }

  Widget _buildGoogleButton() {
    return Obx(() => Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        icon: controller.isGoogleSignInLoading.value
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
              ),
            )
          : Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Image.network(
            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1200px-Google_%22G%22_logo.svg.png',
            height: 18,
          ),
        ),
        label: Text(
          controller.isGoogleSignInLoading.value
            ? 'Menghubungkan...'
            : 'Daftar dengan Google',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        onPressed: controller.isGoogleSignInLoading.value
          ? null
          : controller.registerWithGoogle,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
    ));
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'atau gunakan email',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ),
        Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
      ],
    );
  }

  Widget _buildNameField() {
    return Obx(() {
      final color = !controller.hasNameBeenTouched.value
          ? Colors.grey[300]!
          : controller.isNameValid
          ? Colors.green
          : Colors.red;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller.nameController,
            focusNode: controller.nameFocusNode,
            keyboardType: TextInputType.name,
            decoration: InputDecoration(
              labelText: 'Nama Lengkap',
              hintText: 'Masukkan nama lengkapmu',
              prefixIcon: Icon(Icons.person_outline, color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Color(0xFF667EEA), width: 2.0),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          Obx(
            () => Visibility(
              visible: controller.isNameCriteriaVisible.value,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                child: _validationCheckItem(
                  text: 'Minimal 3 huruf',
                  isValid: controller.isNameMin3Chars.value,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildEmailField() {
    return Obx(() {
      final color = !controller.hasEmailBeenTouched.value
          ? Colors.grey[300]!
          : controller.isEmailValid.value
          ? Colors.green
          : Colors.red;

      return TextFormField(
        controller: controller.emailController,
        focusNode: controller.emailFocusNode,
        keyboardType: TextInputType.emailAddress,
        onChanged: (value) => controller.validateEmail(),
        decoration: InputDecoration(
          labelText: 'Email Aktif',
          hintText: 'mail@mail.com',
          prefixIcon: Icon(Icons.email_outlined, color: Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: color),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: color),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Color(0xFF667EEA), width: 2.0),
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      );
    });
  }

  Widget _buildWhatsappField() {
    return Obx(() {
      final color = !controller.hasWhatsappBeenTouched.value
          ? Colors.grey[300]!
          : controller.isWhatsappValid
          ? Colors.green
          : Colors.red;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller.whatsappController,
            focusNode: controller.whatsappFocusNode,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(
              labelText: 'Nomor WhatsApp',
              hintText: 'Masukkan nomor WhatsApp',
              prefixIcon: Icon(Icons.phone_outlined, color: Colors.grey[600]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Color(0xFF667EEA), width: 2.0),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          Obx(
            () => Visibility(
              visible: controller.isWhatsappCriteriaVisible.value,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                child: Column(
                  children: [
                    _validationCheckItem(
                      text: 'Format nomor diawali 62',
                      isValid: controller.isWhatsappStartsWith62.value,
                    ),
                    _validationCheckItem(
                      text: 'Minimal 10 angka',
                      isValid: controller.isWhatsappMin10Digits.value,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPasswordField() {
    return Obx(() {
      final color = !controller.hasPasswordBeenTouched.value
          ? Colors.grey[300]!
          : controller.isPasswordValid
          ? Colors.green
          : Colors.red;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller.passwordController,
            focusNode: controller.passwordFocusNode,
            obscureText: !controller.isPasswordVisible.value,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Masukkan password',
              prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[600]),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.isPasswordVisible.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: color),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Color(0xFF667EEA), width: 2.0),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          Obx(
            () => Visibility(
              visible: controller.isPasswordCriteriaVisible.value,
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                child: Column(
                  children: [
                    _validationCheckItem(
                      text: 'Minimal 8 karakter',
                      isValid: controller.hasMin8Chars.value,
                    ),
                    _validationCheckItem(
                      text: 'Terdapat 1 huruf kapital',
                      isValid: controller.hasUppercase.value,
                    ),
                    _validationCheckItem(
                      text: 'Terdapat 1 angka',
                      isValid: controller.hasNumber.value,
                    ),
                    _validationCheckItem(
                      text: 'Terdapat 1 karakter simbol',
                      isValid: controller.hasSymbol.value,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCaptchaRow() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Obx(
            () => Checkbox(
              value: controller.isCaptchaChecked.value,
              onChanged: controller.toggleCaptcha,
              activeColor: Color(0xFF667EEA),
            ),
          ),
          Expanded(
            child: Text(
              "Saya bukan robot",
              style: TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.verified_user,
              color: Colors.green,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsText() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'Dengan mendaftar, kamu menyetujui ',
        style: TextStyle(color: Colors.grey[600], fontSize: 14),
        children: [
          TextSpan(
            text: 'syarat dan ketentuan kami',
            style: TextStyle(
              color: Color(0xFF667EEA),
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = () {
              _showTermsAndConditionsDialog();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton() {
    return Obx(
      () => Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
          boxShadow: controller.isFormValid.value
              ? [
                  BoxShadow(
                    color: Color(0xFF667EEA).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ElevatedButton(
          onPressed: controller.isFormValid.value ? controller.register : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Daftarkan Akun',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'Sudah punya akun? ',
        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 16),
        children: [
          TextSpan(
            text: 'Masuk ke akunmu',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = controller.goToLogin,
          ),
        ],
      ),
    );
  }

  Widget _validationCheckItem({required String text, required bool isValid}) {
    return Row(
      children: [
        Icon(
          isValid ? Icons.check_circle : Icons.circle_outlined,
          color: isValid ? Colors.green : Colors.grey[600],
          size: 18,
        ),
        SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: isValid ? Colors.green : Colors.grey[700],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  void _showTermsAndConditionsDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Syarat dan Ketentuan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF667EEA),
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Pendahuluan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Dengan menggunakan aplikasi Luarsekolah, Anda menyetujui syarat dan ketentuan berikut.',
              ),
              SizedBox(height: 16),
              Text(
                '2. Penggunaan Layanan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Anda setuju untuk menggunakan layanan ini hanya untuk tujuan yang sah dan sesuai dengan hukum yang berlaku.',
              ),
              SizedBox(height: 16),
              Text(
                '3. Akun Pengguna',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Anda bertanggung jawab untuk menjaga kerahasiaan akun dan kata sandi Anda.',
              ),
              SizedBox(height: 16),
              Text(
                '4. Privasi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Kami menghargai privasi Anda. Data pribadi yang Anda berikan akan dilindungi sesuai dengan kebijakan privasi kami.',
              ),
              SizedBox(height: 16),
              Text(
                '5. Konten',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Semua materi pembelajaran dan konten dalam aplikasi dilindungi hak cipta dan tidak boleh didistribusikan tanpa izin.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Tutup',
              style: TextStyle(color: Color(0xFF667EEA)),
            ),
          ),
        ],
      ),
    );
  }
}
