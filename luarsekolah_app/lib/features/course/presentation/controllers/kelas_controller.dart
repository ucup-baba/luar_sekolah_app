// lib/features/course/presentation/controllers/kelas_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/app_pages.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
// Import Use Cases
import 'package:luarsekolah_app/features/course/domain/usecases/delete_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_classes.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_category_by_id.dart';

class KelasController extends GetxController {
  // Panggil Use Case
  final GetClassesUseCase getClassesUseCase = Get.find();
  final DeleteClassUseCase deleteClassUseCase = Get.find();
  final GetCategoryByIdUseCase getCategoryByIdUseCase = Get.find(); // Untuk UI

  // Akses daftar kelas lewat Use Case
  RxList<ClassModel> get classes => getClassesUseCase();

  void goToTambahKelas() {
    Get.toNamed(AppRoutes.ADD_CLASS);
  }

  void goToEditKelas(ClassModel kelas) {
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
              // Panggil Use Case
              deleteClassUseCase(id);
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
