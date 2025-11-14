import 'package:flutter/material.dart';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

class AddCategoryUseCase {
  final CourseRepository repository;
  AddCategoryUseCase(this.repository);

  Future<void> call({required String name, required Color color}) {
    return repository.addCategory(name: name, color: color);
  }
}
