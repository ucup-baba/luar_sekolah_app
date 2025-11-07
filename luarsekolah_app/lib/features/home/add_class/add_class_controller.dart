// lib/features/home/add_class/add_class_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:luarsekolah_app/models/class_category_model.dart';
import 'package:luarsekolah_app/models/class_model.dart';
import 'package:luarsekolah_app/service/class_service.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class AddClassController extends GetxController {
  final ClassService classService = Get.find();

  // Form Controllers
  late TextEditingController nameC;
  late TextEditingController priceC;
  late TextEditingController ratingC;

  // State
  final selectedCategories = <ClassCategoryModel>[].obs;
  final thumbnailImage = Rx<File?>(null);
  final isLoading = false.obs;

  // Mode Edit
  final isEditMode = false.obs;
  ClassModel? _editingClass; // Simpan data kelas yg diedit

  String? get editingClassThumbnailPath {
    return _editingClass?.thumbnailPath;
  }

  @override
  void onInit() {
    super.onInit();
    nameC = TextEditingController();
    priceC = TextEditingController();
    ratingC = TextEditingController();

    // Cek jika ini mode edit (dari argumen)
    if (Get.arguments != null && Get.arguments is ClassModel) {
      isEditMode.value = true;
      _editingClass = Get.arguments as ClassModel;

      // Isi form dengan data yang ada
      nameC.text = _editingClass!.name;
      priceC.text = _editingClass!.price;
      ratingC.text = _editingClass!.rating.toString();
      selectedCategories.value = _editingClass!.categoryIds
          .map((id) => classService.getCategoryById(id))
          .toList();
      // (Gambar akan ditampilkan di UI)
    } else {
      // Mode Tambah: Set kategori default jika ada
      if (classService.categories.isNotEmpty) {
        selectedCategories.add(classService.categories.first);
      }
    }
  }

  @override
  void onClose() {
    nameC.dispose();
    priceC.dispose();
    ratingC.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      thumbnailImage.value = File(pickedFile.path);
    }
  }

  void toggleCategorySelection(ClassCategoryModel category) {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
  }

  Future<void> saveClass() async {
    if (nameC.text.isEmpty ||
        priceC.text.isEmpty ||
        ratingC.text.isEmpty ||
        selectedCategories.isEmpty) {
      Get.snackbar(
        'Error',
        'Nama, Harga, Rating, dan minimal 1Kategori wajib diisi.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Validasi gambar (wajib ada jika mode Tambah)
    if (!isEditMode.value && thumbnailImage.value == null) {
      Get.snackbar(
        'Error',
        'Thumbnail wajib diisi.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    final double rating = double.tryParse(ratingC.text) ?? 0.0;

    try {
      final List<String> categoryIds = selectedCategories
          .map((c) => c.id)
          .toList();
      if (isEditMode.value) {
        // --- PROSES EDIT ---
        await classService.editClass(
          id: _editingClass!.id,
          name: nameC.text,
          price: priceC.text,
          rating: rating,
          categoryIds: categoryIds,
          imageFile: thumbnailImage.value, // Kirim null jika gambar tdk diganti
        );
      } else {
        // --- PROSES TAMBAH BARU ---
        await classService.addClass(
          name: nameC.text,
          price: priceC.text,
          rating: rating,
          categoryIds: categoryIds,
          imageFile: thumbnailImage.value!, // Pasti ada krn sudah divalidasi
        );
      }

      isLoading.value = false;
      Get.back(); // Kembali ke Halaman Kelas
      Get.snackbar(
        'Berhasil',
        'Kelas berhasil disimpan.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Gagal', 'Terjadi kesalahan: $e');
    }
  }

  void showAddCategoryDialog() {
    final _categoryNameController = TextEditingController();
    Color _newCategoryColor = Colors.blue;

    Get.dialog(
      AlertDialog(
        title: Text('Buat Kategori Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _categoryNameController,
              decoration: InputDecoration(labelText: 'Nama Kategori'),
            ),
            SizedBox(height: 20),
            Text('Pilih Warna Kategori:'),
            SizedBox(height: 10),
            SingleChildScrollView(
              child: ColorPicker(
                pickerColor: _newCategoryColor,
                onColorChanged: (color) => _newCategoryColor = color,
                pickerAreaHeightPercent: 0.8,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (_categoryNameController.text.isNotEmpty) {
                classService.addCategory(
                  name: _categoryNameController.text,
                  color: _newCategoryColor,
                );
                Get.back();
                // Set kategori baru sebagai yg terpilih
                selectedCategories.add(classService.categories.last);
              }
            },
            child: Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
