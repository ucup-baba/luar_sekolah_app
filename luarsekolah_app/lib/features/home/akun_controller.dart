// lib/features/home/akun_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/service/user_service.dart';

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

  // List untuk dropdown
  final listJenisKelamin = ['Laki-Laki', 'Perempuan'];
  final listPekerjaan = ['Pelajar', 'Mahasiswa', 'Presiden', 'Lainnya'];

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
    }
    if (_userService.statusPekerjaan.value.isNotEmpty) {
      statusPekerjaan.value = _userService.statusPekerjaan.value;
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

  Future<void> saveProfile() async {
    isLoading.value = true;
    
    // Tampilkan "Menyimpan Data..." (sesuai gambar)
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

      // Tampilkan snackbar sukses (sesuai gambar)
      Get.rawSnackbar(
        messageText: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text("Data berhasil disimpan", style: TextStyle(color: Colors.white)),
          ],
        ),
        backgroundColor: Colors.teal, // Warna hijau tosca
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
}