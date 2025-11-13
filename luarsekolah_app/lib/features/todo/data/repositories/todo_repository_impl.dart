import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/todo/data/datasources/todo_local_datasource.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:uuid/uuid.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDataSource localDataSource;
  final Uuid _uuid = Uuid();

  // State di Memory (agar reaktif)
  final RxList<TaskModel> _tasks = <TaskModel>[].obs;
  final RxList<CategoryModel> _categories = <CategoryModel>[].obs;

  TodoRepositoryImpl({required this.localDataSource}) {
    // Load data awal dari Local Storage
    _tasks.value = localDataSource.getTasks();
    _categories.value = localDataSource.getCategories();
  }

  // --- IMPLEMENTASI KONTRAK STATE ---
  @override
  RxList<TaskModel> getTasks() => _tasks;

  @override
  RxList<CategoryModel> getCategories() => _categories;

  // --- IMPLEMENTASI KONTRAK TUGAS ---
  @override
  Future<void> addTask({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) async {
    final newTask = TaskModel(
      id: _uuid.v4(),
      title:
          title, // Di Model kita pakai 'title', di API 'text'. Sesuaikan Model Anda.
      startTime: startTime,
      endTime: endTime,
      categoryId: categoryId,
    );
    _tasks.add(newTask);
    await localDataSource.saveTasks(_tasks); // Simpan ke GetStorage
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);
    await localDataSource.saveTasks(_tasks);
  }

  @override
  Future<void> toggleTaskCompleted(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = _tasks[index];
      task.isCompleted = !task.isCompleted;
      _tasks[index] = task;
      _tasks.refresh();
      await localDataSource.saveTasks(_tasks);
    }
  }

  @override
  Future<void> editTask({
    required String id,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = _tasks[index];
      task.title = title;
      task.startTime = startTime;
      task.endTime = endTime;
      task.categoryId = categoryId;
      _tasks[index] = task;
      _tasks.refresh();
      await localDataSource.saveTasks(_tasks);
    }
  }

  // --- IMPLEMENTASI KONTRAK KATEGORI ---
  @override
  Future<void> addCategory({required String name, required Color color}) async {
    final newCategory = CategoryModel(
      id: _uuid.v4(),
      name: name,
      colorValue: color.value,
    );
    _categories.add(newCategory);
    await localDataSource.saveCategories(_categories);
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

  // --- IMPLEMENTASI LOGIKA BISNIS ---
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
}
