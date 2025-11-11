// lib/data/todo/repositories/todo_repository_impl.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:uuid/uuid.dart';

// 1. Kita 'implements' (menandatangani) kontrak yang kita buat
class TodoRepositoryImpl implements TodoRepository {
  // 2. Ini adalah 'Kulkas' & 'Peralatan' kita
  final GetStorage _storage = GetStorage();
  final Uuid _uuid = Uuid();

  // 3. Ini adalah 'data' yang sebenarnya, di-load dari GetStorage
  final RxList<TaskModel> _tasks = <TaskModel>[].obs;
  final RxList<CategoryModel> _categories = <CategoryModel>[].obs;

  // 4. Kita panggil 'init' untuk memuat data dari disk
  TodoRepositoryImpl() {
    _loadCategoriesFromStorage();
    _loadTasksFromStorage();

    // Buat kategori default jika kosong
    if (_categories.isEmpty) {
      addCategory(name: 'Pendidikan', color: Colors.blue);
      addCategory(name: 'Olahraga', color: Colors.orange);
      addCategory(name: 'Home', color: Colors.purple);
    }
  }

  // ----- IMPLEMENTASI KONTRAK STATE -----
  @override
  RxList<TaskModel> getTasks() {
    return _tasks;
  }

  @override
  RxList<CategoryModel> getCategories() {
    return _categories;
  }

  // ----- IMPLEMENTASI KONTRAK KATEGORI -----
  @override
  Future<void> addCategory({required String name, required Color color}) async {
    final newCategory = CategoryModel(
      id: _uuid.v4(),
      name: name,
      colorValue: color.value,
    );
    _categories.add(newCategory);
    _saveCategoriesToStorage();
  }

  @override
  CategoryModel getCategoryById(String id) {
    return _categories.firstWhere(
      (c) => c.id == id,
      orElse: () => CategoryModel(
        id: 'null',
        name: 'Unknown',
        colorValue: Colors.grey.value,
      ),
    );
  }

  // ----- IMPLEMENTASI KONTRAK TUGAS -----
  @override
  Future<void> addTask({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) async {
    final newTask = TaskModel(
      id: _uuid.v4(),
      title: title,
      startTime: startTime,
      endTime: endTime,
      categoryId: categoryId,
    );
    _tasks.add(newTask);
    _saveTasksToStorage();
    _tasks.refresh();
  }

  @override
  Future<void> editTask({
    required String id,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == id);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      task.title = title;
      task.startTime = startTime;
      task.endTime = endTime;
      task.categoryId = categoryId;
      _tasks[taskIndex] = task;
      _saveTasksToStorage();
      _tasks.refresh();
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);
    _saveTasksToStorage();
    _tasks.refresh();
  }

  @override
  Future<void> toggleTaskCompleted(String id) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == id);
    if (taskIndex != -1) {
      final task = _tasks[taskIndex];
      task.isCompleted = !task.isCompleted;
      _tasks[taskIndex] = task;
      _saveTasksToStorage();
      _tasks.refresh();
    }
  }

  // ----- IMPLEMENTASI KONTRAK LOGIKA BISNIS -----
  @override
  int getTasksCompletedToday() {
    final today = DateTime.now();
    return _tasks
        .where(
          (t) =>
              t.startTime.day == today.day &&
              t.startTime.month == today.month &&
              t.startTime.year == today.year &&
              t.isCompleted,
        )
        .length;
  }

  @override
  int getTotalTasksToday() {
    final today = DateTime.now();
    return _tasks
        .where(
          (t) =>
              t.startTime.day == today.day &&
              t.startTime.month == today.month &&
              t.startTime.year == today.year,
        )
        .length;
  }

  // ----- FUNGSI INTERNAL (GetStorage) -----
  // Ini adalah logika 'GetStorage' yang kita pindahkan
  Future<void> _saveTasksToStorage() async {
    await _storage.write('tasks', _tasks.map((task) => task.toJson()).toList());
  }

  void _loadTasksFromStorage() {
    final data = _storage.read<List>('tasks');
    if (data != null) {
      _tasks.value = data
          .map((task) => TaskModel.fromJson(task as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> _saveCategoriesToStorage() async {
    await _storage.write(
      'categories',
      _categories.map((cat) => cat.toJson()).toList(),
    );
  }

  void _loadCategoriesFromStorage() {
    final data = _storage.read<List>('categories');
    if (data != null) {
      _categories.value = data
          .map((cat) => CategoryModel.fromJson(cat as Map<String, dynamic>))
          .toList();
    }
  }
}
