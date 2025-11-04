// lib/features/home/akun_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/service/user_service.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AkunController extends GetxController {
  final UserService _userService = Get.find();

  // Controllers untuk setiap field di form
  late TextEditingController nameC;
  late TextEditingController tglLahirC;
  late TextEditingController alamatC;

  // State untuk dropdown
  final jenisKelamin = Rx<String?>(null);
  final statusPekerjaan = Rx<String?>(null);

  final isLoading = false.obs;
  final isEditing = false.obs;

  // List untuk dropdown
  final listJenisKelamin = ['Laki-Laki', 'Perempuan'];
  final listPekerjaan = ['Pelajar', 'Mahasiswa', 'Presiden', 'Lainnya'];

  // Getter untuk mengambil data profile image
  String get currentProfileImagePath => _userService.profileImagePath.value;

  @override
  void onInit() {
    super.onInit();
    // Inisialisasi controller
    nameC = TextEditingController();
    tglLahirC = TextEditingController();
    alamatC = TextEditingController();

    // Panggil fungsi untuk memuat data ke form
    loadDataToForm();
  }
  
  void loadDataToForm() {
    // Ambil data dari UserService dan masukkan ke controllers
    nameC.text = _userService.name.value;
    tglLahirC.text = _userService.tanggalLahir.value;
    alamatC.text = _userService.alamat.value;

    // Set nilai awal dropdown (jika tidak kosong)
   if (_userService.jenisKelamin.value.isNotEmpty) {
      jenisKelamin.value = _userService.jenisKelamin.value;
    } else {
      jenisKelamin.value = null; // Pastikan null jika kosong
    }
    if (_userService.statusPekerjaan.value.isNotEmpty) {
      statusPekerjaan.value = _userService.statusPekerjaan.value;
    } else {
      statusPekerjaan.value = null; // Pastikan null jika kosong
    }
  }

  @override
  void onClose() {
    nameC.dispose();
    tglLahirC.dispose();
    alamatC.dispose();
    super.onClose();
  }

  void onGenderChanged(String? value) {
    if (value != null) {
      jenisKelamin.value = value;
    }
  }

  void onPekerjaanChanged(String? value) {
    if (value != null) {
      statusPekerjaan.value = value;
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      await _userService.saveProfileImage(pickedFile.path);
      Get.snackbar("Berhasil", "Foto profil berhasil diperbarui.");
    }
  }

  Future<void> deleteImage() async {
    // Tampilkan dialog konfirmasi sebelum menghapus
    final bool? confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text("Konfirmasi Hapus"),
        content: Text("Apakah Anda yakin ingin menghapus foto profil ini?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false), // Tidak jadi hapus
            child: Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true), // Hapus
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Ya, Hapus"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _userService.deleteProfileImage();
      Get.snackbar("Berhasil", "Foto profil berhasil dihapus.");
    }
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null) {
      // Format tanggal sesuai keinginan (contoh: 1 Januari 1945)
      tglLahirC.text = DateFormat('d MMMM yyyy', 'id_ID').format(picked);
      // Atau format lain: DateFormat('yyyy-MM-dd').format(picked);
    }
  }
  // --- END LOGIC DATE PICKER

// --- MODIFIKASI: Logic Simpan (dengan Konfirmasi) ---
  Future<void> saveProfile() async {
    // 1. Tampilkan dialog konfirmasi "Ya/Tidak"
    final bool? confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text("Simpan Perubahan"),
        content: Text("Apakah Anda yakin ingin menyimpan perubahan ini?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            child: Text("Ya, Simpan"),
          ),
        ],
      ),
    );

    // 2. Jika user menekan "Tidak" atau menutup dialog, hentikan fungsi
    if (confirm != true) return;

    // 3. Jika "Ya", lanjutkan proses simpan
    isLoading.value = true;
    Get.rawSnackbar(
      message: "Menyimpan Data...",
      backgroundColor: Colors.grey[800]!,
      duration: Duration(seconds: 1),
    );
    await Future.delayed(Duration(seconds: 2)); // Simulasi loading

    try {
      await _userService.saveProfile(
        newName: nameC.text,
        newTglLahir: tglLahirC.text,
        newGender: jenisKelamin.value ?? '',
        newPekerjaan: statusPekerjaan.value ?? '',
        newAlamat: alamatC.text,
      );

      isEditing.value = false; // Matikan mode edit

      Get.rawSnackbar(
        messageText: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text("Data berhasil disimpan", style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.teal,
        duration: Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
        margin: EdgeInsets.all(10),
        borderRadius: 8,
      );
    } catch (e) {
      Get.snackbar("Error", "Gagal menyimpan data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // --- BARU: Fungsi untuk tombol "Edit" ---
  void toggleEditMode() {
    if (!isEditing.value) {
      // Saat mengklik 'Edit', kita muat data terbaru (jika ada) ke form
      loadDataToForm();
      isEditing.value = true;
    }
  }
}