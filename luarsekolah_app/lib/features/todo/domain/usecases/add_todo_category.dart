import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:flutter/material.dart';

class AddTodoCategoryUseCase {
  final TodoRepository repository;
  AddTodoCategoryUseCase(this.repository);

  Future<void> call({required String name, required Color color}) {
    return repository.addCategory(name: name, color: color);
  }
}
