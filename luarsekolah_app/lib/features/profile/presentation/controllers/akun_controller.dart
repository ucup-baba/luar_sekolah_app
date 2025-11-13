// lib/features/profile/presentation/controllers/akun_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:luarsekolah_app/features/profile/domain/entities/user_model.dart';
// Import Use Cases
import 'package:luarsekolah_app/features/profile/domain/usecases/get_user.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_user.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_profile_image.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/delete_profile_image.dart';

class AkunController extends GetxController {
  // Inject Use Cases
  final GetUserUseCase getUserUseCase = Get.find();
  final UpdateUserUseCase updateUserUseCase = Get.find();
  final UpdateProfileImageUseCase updateProfileImageUseCase = Get.find();
  final DeleteProfileImageUseCase deleteProfileImageUseCase = Get.find();

  // State User Model (Reaktif)
  final currentUser = Rx<UserModel?>(null);

  // Form Controllers
  late TextEditingController nameC;
  late TextEditingController tglLahirC;
  late TextEditingController alamatC;

  // UI State
  final jenisKelamin = Rx<String?>(null);
  final statusPekerjaan = Rx<String?>(null);
  final isLoading = false.obs;
  final isEditing = false.obs;

  // Data Lists
  final listJenisKelamin = ['Laki-Laki', 'Perempuan'];
  final listPekerjaan = ['Pelajar', 'Mahasiswa', 'Presiden', 'Lainnya'];

  @override
  void onInit() {
    super.onInit();
    nameC = TextEditingController();
    tglLahirC = TextEditingController();
    alamatC = TextEditingController();

    loadUserData();
  }

  // --- Load Data (Panggil UseCase) ---
  Future<void> loadUserData() async {
    final user = await getUserUseCase();
    currentUser.value = user;

    // Isi Form
    nameC.text = user.name;
    tglLahirC.text = user.dateOfBirth;
    alamatC.text = user.address;

    if (user.gender.isNotEmpty) jenisKelamin.value = user.gender;
    if (user.jobStatus.isNotEmpty) statusPekerjaan.value = user.jobStatus;
  }

  @override
  void onClose() {
    nameC.dispose();
    tglLahirC.dispose();
    alamatC.dispose();
    super.onClose();
  }

  // --- UI Actions ---
  void toggleEditMode() {
    if (!isEditing.value) {
      // Reset form ke data terbaru saat mulai edit
      loadUserData();
      isEditing.value = true;
    }
  }

  void onGenderChanged(String? value) {
    if (value != null) jenisKelamin.value = value;
  }

  void onPekerjaanChanged(String? value) {
    if (value != null) statusPekerjaan.value = value;
  }

  // --- Image Logic ---
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      await updateProfileImageUseCase(pickedFile.path);
      loadUserData(); // Refresh data
      Get.snackbar("Berhasil", "Foto profil diperbarui");
    }
  }

  Future<void> deleteImage() async {
    final bool? confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text("Konfirmasi Hapus"),
        content: Text("Hapus foto profil?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text("Ya"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await deleteProfileImageUseCase();
      loadUserData(); // Refresh data
      Get.snackbar("Berhasil", "Foto profil dihapus.");
    }
  }

  // --- Date Logic ---
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      tglLahirC.text = DateFormat('d MMMM yyyy', 'id_ID').format(picked);
    }
  }

  // --- Save Logic ---
  Future<void> saveProfile() async {
    final bool? confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text("Simpan Perubahan"),
        content: Text("Simpan data profil?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text("Tidak"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            child: Text("Ya"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    isLoading.value = true;

    try {
      // Buat object user baru
      final updatedUser = UserModel(
        name: nameC.text,
        email: currentUser.value?.email ?? '', // Email tidak berubah
        dateOfBirth: tglLahirC.text,
        gender: jenisKelamin.value ?? '',
        jobStatus: statusPekerjaan.value ?? '',
        address: alamatC.text,
        // Path gambar tidak diupdate lewat sini
      );

      await updateUserUseCase(updatedUser);

      // Refresh data lokal di controller
      await loadUserData();

      isEditing.value = false;
      Get.snackbar(
        "Berhasil",
        "Data tersimpan",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar("Error", "Gagal menyimpan: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
