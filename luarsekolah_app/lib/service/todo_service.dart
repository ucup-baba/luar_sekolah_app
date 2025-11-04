// lib/service/todo_service.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/models/category_model.dart';
import 'package:luarsekolah_app/models/task_model.dart';
import 'package:uuid/uuid.dart'; // Jalankan: flutter pub add uuid

class TodoService extends GetxService {
  final _storage = GetStorage();
  final _uuid = Uuid();

  // ----- STATE -----
  // Ini adalah "sumber kebenaran" untuk seluruh aplikasi
  final tasks = <TaskModel>[].obs;
  final categories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadCategoriesFromStorage();
    _loadTasksFromStorage();

    // Buat kategori default jika kosong
    if (categories.isEmpty) {
      addCategory(name: 'Pendidikan', color: Colors.blue);
      addCategory(name: 'Olahraga', color: Colors.orange);
      addCategory(name: 'Home', color: Colors.purple);
    }
  }

  // ----- OPERASI KATEGORI -----
  void addCategory({required String name, required Color color}) {
    final newCategory = CategoryModel(
      id: _uuid.v4(),
      name: name,
      colorValue: color.value,
    );
    categories.add(newCategory);
    _saveCategoriesToStorage();
  }

  CategoryModel getCategoryById(String id) {
    return categories.firstWhere((c) => c.id == id,
        orElse: () => CategoryModel(
            id: 'null', name: 'Unknown', colorValue: Colors.grey.value));
  }

  // ----- OPERASI TUGAS -----
  void addTask({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) {
    final newTask = TaskModel(
      id: _uuid.v4(),
      title: title,
      startTime: startTime,
      endTime: endTime,
      categoryId: categoryId,
    );
    tasks.add(newTask);
    _saveTasksToStorage();
    tasks.refresh(); // PENTING: Pemicu update
  }

  void editTask({
    required String id,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) {
    final taskIndex = tasks.indexWhere((task) => task.id == id);
    if (taskIndex != -1) {
      final task = tasks[taskIndex];
      task.title = title;
      task.startTime = startTime;
      task.endTime = endTime;
      task.categoryId = categoryId;
      tasks[taskIndex] = task;
      _saveTasksToStorage();
      tasks.refresh(); // PENTING: Pemicu update
    }
  }

  void deleteTask(String id) {
    tasks.removeWhere((task) => task.id == id);
    _saveTasksToStorage();
    tasks.refresh(); // PENTING: Pemicu update
  }

  void toggleTaskCompleted(String id) {
    final taskIndex = tasks.indexWhere((task) => task.id == id);
    if (taskIndex != -1) {
      final task = tasks[taskIndex];
      task.isCompleted = !task.isCompleted;
      tasks[taskIndex] = task;
    _saveTasksToStorage();
    tasks.refresh(); // PENTING: Pemicu update
  }
  }
  
  // ----- HITUNGAN SUMMARY -----
  int getTasksCompletedToday() {
    final today = DateTime.now();
    return tasks
        .where((t) =>
            t.startTime.day == today.day &&
            t.startTime.month == today.month &&
            t.startTime.year == today.year &&
            t.isCompleted)
        .length;
  }
  
  int getTotalTasksToday() {
     final today = DateTime.now();
    return tasks
        .where((t) =>
            t.startTime.day == today.day &&
            t.startTime.month == today.month &&
            t.startTime.year == today.year)
        .length;
  }

  // ----- PENYIMPANAN LOKAL -----
  void _saveTasksToStorage() {
    // Konversi List<TaskModel> ke List<Map<String, dynamic>>
    _storage.write('tasks', tasks.map((task) => task.toJson()).toList());
  }

  void _loadTasksFromStorage() {
    // Baca data
    final data = _storage.read<List>('tasks');
    if (data != null) {
      // Konversi kembali List<Map> ke List<TaskModel>
      tasks.value = data
          .map((task) => TaskModel.fromJson(task as Map<String, dynamic>))
          .toList();
    }
  }

  void _saveCategoriesToStorage() {
    _storage.write(
        'categories', categories.map((cat) => cat.toJson()).toList());
  }

  void _loadCategoriesFromStorage() {
    final data = _storage.read<List>('categories');
    if (data != null) {
      categories.value = data
          .map((cat) => CategoryModel.fromJson(cat as Map<String, dynamic>))
          .toList();
    }
  }
}