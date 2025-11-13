import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/login/presentation/controllers/login_controller.dart'; // Sesuaikan path

class LoginPage extends GetView<LoginController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                // 1. Logo
                Align(
                  alignment: Alignment.topLeft,
                  child: Image.network(
                    'https://cdn.rri.co.id/berita/Bandung/o/1721293493917-content_logo/8jy7nskrmy1tm2n.png',
                    height: 50,
                  ),
                ),
                SizedBox(height: 16),

                // 2. Headers
                Text(
                  'Masuk ke Akunmu Untuk Lanjut Akses ke Luarsekolah',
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
                _buildGoogleButton(),
                SizedBox(height: 16),

                // 4. Divider
                _buildDivider(),
                SizedBox(height: 16),

                // 5. Form Fields
                _buildTextField(
                  controller: controller.emailController,
                  label: 'Email',
                  hint: 'Masukkan email terdaftar',
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 16),

                Obx(
                  () => _buildTextField(
                    controller: controller.passwordController,
                    label: 'Password',
                    hint: 'Masukkan password',
                    obscureText: !controller.isPasswordVisible.value,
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
                ),
                SizedBox(height: 8),

                // 6. Lupa Password
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: controller.forgotPassword,
                    child: Text(
                      'Lupa password',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // 7. reCAPTCHA
                _buildCaptchaRow(),
                SizedBox(height: 16),

                // 8. Login Button
                _buildLoginButton(),
                SizedBox(height: 24),

                // 9. Register Link
                _buildRichText(
                  'Belum punya akun? ',
                  'Daftar Sekarang',
                  controller.goToRegister,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildGoogleButton() {
    return OutlinedButton.icon(
      icon: Image.network(
        'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1200px-Google_%22G%22_logo.svg.png',
        height: 21,
      ),
      label: Text(
        'Masuk dengan Google',
        style: TextStyle(color: Colors.black54),
      ),
      onPressed: () {
        // TODO: Logika Google Sign-In
      },
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(color: Colors.grey[300]!),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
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
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.blue[700]!, width: 2.0),
        ),
        suffixIcon: suffixIcon,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
    );
  }

  Widget _buildCaptchaRow() {
    return Row(
      children: [
        Obx(
          () => Checkbox(
            value: controller.isCaptchaChecked.value,
            onChanged: controller.toggleCaptcha,
          ),
        ),
        Text('I\'m not a robot'),
        Spacer(),
        Icon(Icons.shield_outlined, color: Colors.blue[700], size: 30),
      ],
    );
  }

  Widget _buildLoginButton() {
    return Obx(
      () => ElevatedButton(
        onPressed: controller.isFormValid.value ? controller.login : null,
        child: Text('Masuk'),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12),
          textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          backgroundColor: Colors.blue[700],
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey[300],
          disabledForegroundColor: Colors.grey[500],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
      ),
    );
  }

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
