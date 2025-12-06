import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';

class TodoLocalDataSource {
  final GetStorage _storage = GetStorage();

  // --- TASKS ---
  List<TaskModel> getTasks() {
    final data = _storage.read<List>('tasks');
    if (data != null) {
      return data
          .map((task) => TaskModel.fromJson(task as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<void> saveTasks(List<TaskModel> tasks) async {
    await _storage.write('tasks', tasks.map((t) => t.toJson()).toList());
  }

  // --- CATEGORIES ---
  List<CategoryModel> getCategories() {
    final data = _storage.read<List>('categories');
    if (data != null) {
      return data
          .map((cat) => CategoryModel.fromJson(cat as Map<String, dynamic>))
          .toList();
    }
    // Return default categories if empty
    return [
      CategoryModel(id: '1', name: 'Pendidikan', colorValue: Colors.blue.toARGB32()),
      CategoryModel(id: '2', name: 'Olahraga', colorValue: Colors.orange.toARGB32()),
      CategoryModel(id: '3', name: 'Home', colorValue: Colors.purple.toARGB32()),
    ];
  }

  Future<void> saveCategories(List<CategoryModel> categories) async {
    await _storage.write(
      'categories',
      categories.map((c) => c.toJson()).toList(),
    );
  }
}
