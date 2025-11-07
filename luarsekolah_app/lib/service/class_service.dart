// lib/service/class_service.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/models/class_category_model.dart';
import 'package:luarsekolah_app/models/class_model.dart';
import 'package:uuid/uuid.dart';

class ClassService extends GetxService {
  final _storage = GetStorage();
  final _uuid = Uuid();

  // ----- STATE -----
  final classes = <ClassModel>[].obs;
  final categories = <ClassCategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadCategoriesFromStorage();
    _loadClassesFromStorage();

    // Buat kategori default jika kosong
    if (categories.isEmpty) {
      addCategory(name: 'Prakerja', color: Colors.blue);
      addCategory(name: 'SPL', color: Colors.green);
      addCategory(name: 'Digital', color: Colors.orange);
    }
  }

  // ----- OPERASI KATEGORI -----
  void addCategory({required String name, required Color color}) {
    final newCategory = ClassCategoryModel(
      id: _uuid.v4(),
      name: name,
      colorValue: color.value,
    );
    categories.add(newCategory);
    _saveCategoriesToStorage();
  }

  ClassCategoryModel getCategoryById(String id) {
    return categories.firstWhere(
      (c) => c.id == id,
      orElse: () => ClassCategoryModel(
        id: 'null',
        name: 'Unknown',
        colorValue: Colors.grey.value,
      ),
    );
  }

  // ----- OPERASI KELAS (CRUD) -----
  Future<void> addClass({
    required String name,
    required String price,
    required List<String> categoryIds,
    required File imageFile,
    required double rating,
  }) async {
    // Di aplikasi nyata, Anda akan meng-upload ke server.
    // Di sini kita hanya menyimpannya secara lokal.
    final newClass = ClassModel(
      id: _uuid.v4(),
      name: name,
      price: price,
      categoryIds: categoryIds,
      thumbnailPath: imageFile.path,
      rating: rating,
    );
    classes.add(newClass);
    _saveClassesToStorage();
    classes.refresh();
  }

  Future<void> editClass({
    required String id,
    required String name,
    required String price,
    required List<String> categoryIds,
    File? imageFile,
    required double rating,
    // Opsional: null jika gambar tidak diubah
  }) async {
    final index = classes.indexWhere((c) => c.id == id);
    if (index != -1) {
      final oldClass = classes[index];

      // Tentukan path gambar
      String thumbnailPath = oldClass.thumbnailPath; // Defaultnya pakai yg lama
      if (imageFile != null) {
        thumbnailPath = imageFile.path; // Pakai yg baru jika ada
      }

      final updatedClass = ClassModel(
        id: id,
        name: name,
        price: price,
        categoryIds: categoryIds,
        thumbnailPath: thumbnailPath,
        rating: rating,
      );

      classes[index] = updatedClass;
      _saveClassesToStorage();
      classes.refresh();
    }
  }

  Future<void> deleteClass(String id) async {
    classes.removeWhere((c) => c.id == id);
    _saveClassesToStorage();
    classes.refresh();
  }

  // ----- PENYIMPANAN LOKAL -----
  void _saveClassesToStorage() {
    _storage.write('classes', classes.map((c) => c.toJson()).toList());
  }

  void _loadClassesFromStorage() {
    final data = _storage.read<List>('classes');
    if (data != null) {
      classes.value = data
          .map((c) => ClassModel.fromJson(c as Map<String, dynamic>))
          .toList();
    }
  }

  void _saveCategoriesToStorage() {
    _storage.write(
      'class_categories',
      categories.map((cat) => cat.toJson()).toList(),
    );
  }

  void _loadCategoriesFromStorage() {
    final data = _storage.read<List>('class_categories');
    if (data != null) {
      categories.value = data
          .map(
            (cat) => ClassCategoryModel.fromJson(cat as Map<String, dynamic>),
          )
          .toList();
    }
  }
}
