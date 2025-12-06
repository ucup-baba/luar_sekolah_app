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

  Future<void> goToTambahKelas() async {
    final result = await Get.toNamed(AppRoutes.addClass);
    if (result == true) {
      _showSuccessSnackbar('Kelas berhasil ditambahkan.');
    }
  }

  Future<void> goToEditKelas(ClassModel kelas) async {
    final result = await Get.toNamed(AppRoutes.addClass, arguments: kelas);
    if (result == true) {
      _showSuccessSnackbar('Kelas berhasil diperbarui.');
    }
  }

  void _showSuccessSnackbar(String message) {
    // Use post-frame callback to ensure overlay is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text(message),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    });
  }

  Future<void> deleteKelas(String id) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Hapus Kelas'),
        content: Text('Apakah Anda yakin ingin menghapus kelas ini?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Panggil Use Case untuk menghapus kelas
      await deleteClassUseCase(id);
      
      // Tampilkan snackbar dengan aman menggunakan ScaffoldMessenger
      _showSuccessSnackbar('Kelas berhasil dihapus.');
    } catch (e) {
      debugPrint('Error deleting class: $e');
      _showErrorSnackbar('Terjadi kesalahan saat menghapus kelas.');
    }
  }

  void _showErrorSnackbar(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context != null) {
        ScaffoldMessenger.of(Get.context!).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 12),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    });
  }
}
