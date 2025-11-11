import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:flutter/material.dart';

class AddCategoryUseCase {
  final TodoRepository repository;
  AddCategoryUseCase(this.repository);

  Future<void> call({required String name, required Color color}) {
    return repository.addCategory(name: name, color: color);
  }
}
