// lib/features/course/presentation/controllers/add_class_controller.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
// Import Entities
import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
// Import Use Cases
import 'package:luarsekolah_app/features/course/domain/usecases/add_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/edit_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_categories.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/add_category.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_category_by_id.dart';

class AddClassController extends GetxController {
  // Inject Use Cases
  final AddClassUseCase addClassUseCase = Get.find();
  final EditClassUseCase editClassUseCase = Get.find();
  final GetCategoriesUseCase getCategoriesUseCase = Get.find();
  final AddCategoryUseCase addCategoryUseCase = Get.find();
  final GetCategoryByIdUseCase getCategoryByIdUseCase = Get.find();

  // Akses kategori lewat Use Case
  RxList<ClassCategoryModel> get categories => getCategoriesUseCase();

  late TextEditingController nameC;
  late TextEditingController priceC;
  late TextEditingController ratingC;

  final selectedCategories = <ClassCategoryModel>[].obs;
  final thumbnailImage = Rx<File?>(null);
  final isLoading = false.obs;

  final isEditMode = false.obs;
  ClassModel? _editingClass;

  @override
  void onInit() {
    super.onInit();
    nameC = TextEditingController();
    priceC = TextEditingController();
    ratingC = TextEditingController();

    if (Get.arguments != null && Get.arguments is ClassModel) {
      isEditMode.value = true;
      _editingClass = Get.arguments as ClassModel;

      nameC.text = _editingClass!.name;
      priceC.text = _editingClass!.price;
      ratingC.text = _editingClass!.rating.toString();

      // Load kategori yang terpilih
      selectedCategories.value = _editingClass!.categoryIds
          .map((id) => getCategoryByIdUseCase(id))
          .toList();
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

  // Helper getter untuk UI
  String? get editingClassThumbnailPath => _editingClass?.thumbnailPath;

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
        selectedCategories.isEmpty ||
        ratingC.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Semua field wajib diisi.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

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
    final List<String> categoryIds = selectedCategories
        .map((c) => c.id)
        .toList();

    try {
      if (isEditMode.value) {
        // Panggil Use Case Edit
        await editClassUseCase(
          id: _editingClass!.id,
          name: nameC.text,
          price: priceC.text,
          categoryIds: categoryIds,
          imageFile: thumbnailImage.value,
          rating: rating,
        );
      } else {
        // Panggil Use Case Add
        await addClassUseCase(
          name: nameC.text,
          price: priceC.text,
          categoryIds: categoryIds,
          imageFile: thumbnailImage.value!,
          rating: rating,
        );
      }

      isLoading.value = false;
      Get.back();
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
            ColorPicker(
              pickerColor: _newCategoryColor,
              onColorChanged: (color) => _newCategoryColor = color,
              pickerAreaHeightPercent: 0.8,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (_categoryNameController.text.isNotEmpty) {
                // Panggil Use Case Add Category
                addCategoryUseCase(
                  name: _categoryNameController.text,
                  color: _newCategoryColor,
                );
                Get.back();
                if (categories.isNotEmpty) {
                  selectedCategories.add(categories.last);
                }
              }
            },
            child: Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
