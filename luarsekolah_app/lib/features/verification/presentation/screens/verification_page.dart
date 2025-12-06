import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/verification/presentation/controllers/verification_controller.dart';

class VerificationPage extends GetView<VerificationController> {
  const VerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Ikon Email
              Icon(
                Icons.mail_outline, // Ganti dengan gambar Anda jika mau
                size: 80,
                color: Colors.blue[700],
              ),
              SizedBox(height: 32),

              // 2. Judul
              Text(
                'Email Verifikasi Sudah Dikirim ke Emailmu',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 16),

              // 3. Teks Deskripsi (Reaktif)
              Obx(
                () => Text.rich(
                  TextSpan(
                    text: 'Silakan cek kotak masuk di email ',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    children: [
                      TextSpan(
                        text: controller.email.value,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      TextSpan(
                        text:
                            ' untuk melakukan verifikasi akunmu. Jika kamu tidak menerima pesan di kotak masukmu, coba untuk cek di folder spam atau ',
                      ),
                      TextSpan(
                        text: 'kirim ulang verifikasi',
                        style: TextStyle(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.bold,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = controller.resendVerification,
                      ),
                      TextSpan(text: '.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 32),

              // 4. Link Halaman Masuk
              GestureDetector(
                onTap: controller.goToLogin,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Akses halaman masuk',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blue[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward, // Ganti dengan ikon "open_in_new"
                      size: 18,
                      color: Colors.blue[700],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
