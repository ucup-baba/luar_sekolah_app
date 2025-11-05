// lib/features/home/kelas_controller.dart
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:luarsekolah_app/app_pages.dart';
import 'package:luarsekolah_app/models/class_model.dart';
import 'package:luarsekolah_app/service/class_service.dart';

class KelasController extends GetxController {
  final ClassService classService = Get.find();

  void goToTambahKelas() {
    Get.toNamed(AppRoutes.ADD_CLASS);
  }

  void goToEditKelas(ClassModel kelas) {
    // Kirim objek 'kelas' sebagai argumen ke halaman edit
    Get.toNamed(AppRoutes.ADD_CLASS, arguments: kelas);
  }

  void deleteKelas(String id) {
    Get.dialog(
      AlertDialog(
        title: Text('Hapus Kelas'),
        content: Text('Apakah Anda yakin ingin menghapus kelas ini?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              classService.deleteClass(id);
              Get.back();
              Get.snackbar('Berhasil', 'Kelas telah dihapus.');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
