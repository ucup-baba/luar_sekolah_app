// lib/features/course/data/repositories/course_repository_impl.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';
import 'package:luarsekolah_app/core/services/local_notification_service.dart';
import 'package:uuid/uuid.dart';

// 1. Implementasi Kontrak CourseRepository
class CourseRepositoryImpl implements CourseRepository {
  final GetStorage _storage = GetStorage();
  final Uuid _uuid = Uuid();

  // 2. State Data (disimpan di memori & sinkron ke storage)
  final RxList<ClassModel> _classes = <ClassModel>[].obs;
  final RxList<ClassCategoryModel> _categories = <ClassCategoryModel>[].obs;

  // 3. Constructor: Muat data saat repository dibuat
  CourseRepositoryImpl() {
    _loadCategoriesFromStorage();
    _loadClassesFromStorage();

    // Buat kategori default jika kosong
    if (_categories.isEmpty) {
      addCategory(name: 'Prakerja', color: Colors.blue);
      addCategory(name: 'SPL', color: Colors.green);
      addCategory(name: 'Digital', color: Colors.orange);
    }
  }

  // ----- IMPLEMENTASI KONTRAK STATE -----
  @override
  RxList<ClassModel> getClasses() => _classes;

  @override
  RxList<ClassCategoryModel> getCategories() => _categories;

  // ----- IMPLEMENTASI KONTRAK KATEGORI -----
  @override
  Future<void> addCategory({required String name, required Color color}) async {
    final newCategory = ClassCategoryModel(
      id: _uuid.v4(),
      name: name,
      colorValue: color.toARGB32(),
    );
    _categories.add(newCategory);
    _saveCategoriesToStorage();
  }

  @override
  ClassCategoryModel getCategoryById(String id) {
    return _categories.firstWhere(
      (c) => c.id == id,
      orElse: () => ClassCategoryModel(
        id: 'null',
        name: 'Unknown',
        colorValue: Colors.grey.toARGB32(),
      ),
    );
  }

  // ----- IMPLEMENTASI KONTRAK KELAS (CRUD) -----
  @override
  Future<void> addClass({
    required String name,
    required String price,
    required List<String> categoryIds,
    required File imageFile,
    required double rating,
  }) async {
    final newClass = ClassModel(
      id: _uuid.v4(),
      name: name,
      price: price,
      categoryIds: categoryIds,
      thumbnailPath: imageFile.path,
      rating: rating,
    );
    _classes.add(newClass);
    _saveClassesToStorage();
    _classes.refresh();
    
    // Send notification for new class
    try {
      LocalNotificationService().showNewClassNotification(name);
    } catch (e) {
      debugPrint('Error sending new class notification: $e');
    }
  }

  @override
  Future<void> editClass({
    required String id,
    required String name,
    required String price,
    required List<String> categoryIds,
    File? imageFile,
    required double rating,
  }) async {
    final index = _classes.indexWhere((c) => c.id == id);
    if (index != -1) {
      final oldClass = _classes[index];

      // Tentukan path gambar (pakai lama jika tidak ada yg baru)
      String thumbnailPath = oldClass.thumbnailPath;
      if (imageFile != null) {
        thumbnailPath = imageFile.path;
      }

      final updatedClass = ClassModel(
        id: id,
        name: name,
        price: price,
        categoryIds: categoryIds,
        thumbnailPath: thumbnailPath,
        rating: rating,
      );

      _classes[index] = updatedClass;
      _saveClassesToStorage();
      _classes.refresh();
    }
  }

  @override
  Future<void> deleteClass(String id) async {
    _classes.removeWhere((c) => c.id == id);
    _saveClassesToStorage();
    _classes.refresh();
  }

  // ----- FUNGSI INTERNAL (GetStorage Helper) -----
  void _saveClassesToStorage() {
    _storage.write('classes', _classes.map((c) => c.toJson()).toList());
  }

  void _loadClassesFromStorage() {
    final data = _storage.read<List>('classes');
    if (data != null) {
      _classes.value = data
          .map((c) => ClassModel.fromJson(c as Map<String, dynamic>))
          .toList();
    }
  }

  void _saveCategoriesToStorage() {
    _storage.write(
      'class_categories',
      _categories.map((cat) => cat.toJson()).toList(),
    );
  }

  void _loadCategoriesFromStorage() {
    final data = _storage.read<List>('class_categories');
    if (data != null) {
      _categories.value = data
          .map(
            (cat) => ClassCategoryModel.fromJson(cat as Map<String, dynamic>),
          )
          .toList();
    }
  }
}
