import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <-- PENTING: Untuk FilteringTextInputFormatter
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/register/presentation/controllers/register_controller.dart';

// Gunakan GetView untuk akses controller secara otomatis
class RegistrationPage extends GetView<RegistrationController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 32.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Logo (Gunakan logo Anda)
                Align(
                  alignment: Alignment.topLeft,
                  child: Image.network(
                    'https://cdn.rri.co.id/berita/Bandung/o/1721293493917-content_logo/8jy7nskrmy1tm2n.png',
                    height: 50,
                    errorBuilder: (context, error, stackTrace) {
                      return Text('Gagal memuat gambar: $error');
                    },
                  ),
                ),
                SizedBox(height: 16),

                // 2. Headers
                Text(
                  'Daftarkan Akun Untuk Lanjut Akses ke Luarsekolah',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Satu akun untuk akses Luarsekolah dan BelajarBekerja',
                  style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                ),
                SizedBox(height: 24),

                // 3. Google Button
                OutlinedButton.icon(
                  icon: Image.network(
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1200px-Google_%22G%22_logo.svg.png',
                    height: 21,
                  ),
                  label: Text(
                    'Daftar dengan Google',
                    style: TextStyle(color: Colors.black54),
                  ),
                  onPressed: () {
                    // Logika daftar Google
                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Colors.grey[300]!),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // 4. Divider "atau"
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey[300])),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        'atau gunakan email',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey[300])),
                  ],
                ),
                SizedBox(height: 16),

                // 5. Form Fields
                // --- FIELD NAMA LENGKAP ---
                Obx(() {
                  final color = !controller.hasNameBeenTouched.value
                      ? Colors.grey[300]! // Default
                      : controller.isNameValid
                      ? Colors
                            .green // Valid
                      : Colors.red; // Error

                  return TextFormField(
                    controller: controller.nameController,
                    focusNode: controller.nameFocusNode, // Pasang FocusNode
                    keyboardType: TextInputType.name,
                    decoration: _buildInputDecoration(
                      'Nama Lengkap',
                      'Masukkan nama lengkapmu',
                      color,
                    ),
                  );
                }),
                // Kriteria Nama
                Obx(
                  () => Visibility(
                    visible: controller.isNameCriteriaVisible.value,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                      child: Column(
                        children: [
                          _ValidationCheckItem(
                            text: 'Minimal 3 huruf',
                            isValid: controller.isNameMin3Chars.value,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // --- FIELD EMAIL ---
                Obx(() {
                  final color = !controller.hasEmailBeenTouched.value
                      ? Colors.grey[300]! // Default
                      : controller.isEmailValid.value
                      ? Colors
                            .green // Valid
                      : Colors.red; // Error

                  return TextFormField(
                    controller: controller.emailController,
                    focusNode: controller.emailFocusNode, // Pasang FocusNode
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) => controller.validateEmail(),
                    decoration: _buildInputDecoration(
                      'Email Aktif',
                      'mail@mail.xo',
                      color,
                    ),
                  );
                }),
                SizedBox(height: 16),

                // --- FIELD WHATSAPP ---
                Obx(() {
                  final color = !controller.hasWhatsappBeenTouched.value
                      ? Colors.grey[300]! // Default
                      : controller.isWhatsappValid
                      ? Colors
                            .green // Valid
                      : Colors.red; // Error

                  return TextFormField(
                    controller: controller.whatsappController,
                    focusNode: controller.whatsappFocusNode,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter
                          .digitsOnly, // Hanya izinkan angka
                    ],
                    decoration: _buildInputDecoration(
                      'Nomor Whatsapp Aktif',
                      'Masukkan nomor whatsapp...',
                      color,
                    ),
                  );
                }),

                // --- FIX: Kriteria WhatsApp yang Hilang ---
                Obx(
                  () => Visibility(
                    visible: controller.isWhatsappCriteriaVisible.value,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                      child: Column(
                        children: [
                          _ValidationCheckItem(
                            text: 'Format nomor diawali 62',
                            isValid: controller.isWhatsappStartsWith62.value,
                          ),
                          _ValidationCheckItem(
                            text: 'Minimal 10 angka',
                            isValid: controller.isWhatsappMin10Digits.value,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16), // Pastikan ada SizedBox setelah kriteria
                // --- FIELD PASSWORD ---
                Obx(() {
                  final color = !controller.hasPasswordBeenTouched.value
                      ? Colors.grey[300]! // Default
                      : controller.isPasswordValid
                      ? Colors
                            .green // Valid
                      : Colors.red; // Error

                  return TextFormField(
                    controller: controller.passwordController,
                    focusNode: controller.passwordFocusNode, // Pasang FocusNode
                    obscureText: !controller.isPasswordVisible.value,
                    decoration: _buildInputDecoration(
                      'Password',
                      'Masukkan password...',
                      color,
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isPasswordVisible.value
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: controller.togglePasswordVisibility,
                      ),
                    ),
                  );
                }),
                // Kriteria Password
                Obx(
                  () => Visibility(
                    visible: controller.isPasswordCriteriaVisible.value,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8.0, left: 4.0),
                      child: Column(
                        children: [
                          _ValidationCheckItem(
                            text: 'Minimal 8 karakter',
                            isValid: controller.hasMin8Chars.value,
                          ),
                          _ValidationCheckItem(
                            text: 'Terdapat 1 huruf kapital',
                            isValid: controller.hasUppercase.value,
                          ),
                          _ValidationCheckItem(
                            text: 'Terdapat 1 angka',
                            isValid: controller.hasNumber.value,
                          ),
                          _ValidationCheckItem(
                            text: 'Terdapat 1 karakter simbol (!, @, dst)',
                            isValid: controller.hasSymbol.value,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // 6. reCAPTCHA
                Row(
                  children: [
                    Obx(
                      () => Checkbox(
                        value: controller.isCaptchaChecked.value,
                        onChanged: controller.toggleCaptcha,
                      ),
                    ),
                    Text('I\'m not a robot'),
                    Spacer(),
                    Icon(
                      Icons.shield_outlined,
                      color: Colors.blue[700],
                      size: 30,
                    ),
                  ],
                ),
                SizedBox(height: 16),

                // 7. Register Button
                Obx(
                  // <-- 1. Tambahkan Obx kembali
                  () => ElevatedButton(
                    // 2. Buat onPressed menjadi kondisional
                    onPressed: controller.isFormValid.value
                        ? controller.register
                        : null, // <-- null akan membuat tombol non-aktif
                    child: Text('Daftarkan Akun'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      textStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,

                      // 3. Style ini akan otomatis terpakai saat onPressed: null
                      disabledBackgroundColor: Colors.grey[300],
                      disabledForegroundColor: Colors.grey[500],

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // 8. Terms Text
                _buildRichText(
                  'Dengan mendaftar di Luarsekolah, kamu menyetujui ',
                  'syarat dan ketentuan kami',
                  () {
                    // Buka link syarat & ketentuan
                  },
                ),
                SizedBox(height: 24),

                // 9. Login Link
                _buildRichText('Sudah punya akun? ', 'Masuk ke akunmu', () {
                  // Pindah ke halaman login
                  controller.goToLogin();
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper untuk dekorasi Input ---
  InputDecoration _buildInputDecoration(
    String label,
    String hint,
    Color borderColor, {
    Widget? suffixIcon,
  }) {
    final color = borderColor;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: color),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: color, width: 2.0),
      ),
      suffixIcon: suffixIcon,
      floatingLabelBehavior: FloatingLabelBehavior.always,
    );
  }

  // --- Helper widget untuk item kriteria validasi ---
  Widget _ValidationCheckItem({required String text, required bool isValid}) {
    return Row(
      children: [
        Icon(
          isValid
              ? Icons.check_circle
              : Icons.circle_outlined, // Sedikit diubah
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

  // --- Helper widget untuk rich text (link) ---
  Widget _buildRichText(String text1, String text2, VoidCallback onTap) {
    return Text.rich(
      TextSpan(
        text: text1,
        style: TextStyle(color: Colors.grey[600], fontSize: 14),
        children: [
          TextSpan(
            text: text2,
            style: TextStyle(
              color: Colors.blue[700],
              fontWeight: FontWeight.bold,
            ),
            recognizer: TapGestureRecognizer()..onTap = onTap,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
