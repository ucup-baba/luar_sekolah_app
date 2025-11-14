// lib/features/course/domain/repositories/course_repository.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';

abstract class CourseRepository {
  // --- KONTRAK STATE (STREAM DATA) ---
  RxList<ClassModel> getClasses();
  RxList<ClassCategoryModel> getCategories();

  // --- KONTRAK KATEGORI ---
  Future<void> addCategory({required String name, required Color color});
  ClassCategoryModel getCategoryById(String id);

  // --- KONTRAK KELAS (CRUD) ---
  Future<void> addClass({
    required String name,
    required String price,
    required List<String> categoryIds,
    required File imageFile,
    required double rating,
  });

  Future<void> editClass({
    required String id,
    required String name,
    required String price,
    required List<String> categoryIds,
    File? imageFile,
    required double rating,
  });

  Future<void> deleteClass(String id);
}
