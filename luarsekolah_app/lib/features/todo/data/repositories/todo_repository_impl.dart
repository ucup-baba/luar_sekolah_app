import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

// --- IMPORT BARU ---
import 'package:luarsekolah_app/features/todo/data/datasources/todo_firestore_datasource.dart';

class TodoRepositoryImpl implements TodoRepository {
  // --- GANTI DATASOURCE ---
  final TodoFirestoreDataSource firestoreDataSource;
  // final TodoLocalDataSource localDataSource; (HAPUS INI)

  final Uuid _uuid = Uuid();

  // State Memory (Untuk UI agar tetap reaktif)
  final RxList<TaskModel> _tasks = <TaskModel>[].obs;

  // (Kategori kita biarkan hardcoded/lokal dulu agar simpel, atau bisa dipindah ke Firestore juga nanti)
  final RxList<CategoryModel> _categories = <CategoryModel>[].obs;

  TodoRepositoryImpl({required this.firestoreDataSource}) {
    // Load data awal dari Firestore saat aplikasi dibuka
    _fetchTasksFromFirebase();

    // Kategori Default
    _categories.addAll([
      CategoryModel(id: '1', name: 'Pendidikan', colorValue: Colors.blue.value),
      CategoryModel(id: '2', name: 'Olahraga', colorValue: Colors.orange.value),
      CategoryModel(id: '3', name: 'Home', colorValue: Colors.purple.value),
    ]);
  }

  // Fungsi Helper untuk ambil data
  Future<void> _fetchTasksFromFirebase() async {
    try {
      final tasks = await firestoreDataSource.getTasks();
      _tasks.value = tasks;
    } catch (e) {
      print("Gagal mengambil data: $e");
    }
  }

  @override
  Future<List<TaskModel>> getTasks({
    int limit = 10,
    TaskModel? lastTask,
  }) async {
    return await firestoreDataSource.getTasks(limit: limit, lastTask: lastTask);
  }

  @override
  Future<void> addTask({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) async {
    final newTask = TaskModel(
      id: _uuid.v4(), // Generate ID unik
      title: title,
      startTime: startTime,
      endTime: endTime,
      categoryId: categoryId,
    );

    // 1. Simpan ke Firebase
    await firestoreDataSource.addTask(newTask);
    // 2. Update UI Lokal
    _tasks.add(newTask);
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
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final updatedTask = TaskModel(
        id: id,
        title: title,
        startTime: startTime,
        endTime: endTime,
        categoryId: categoryId,
        isCompleted: _tasks[index].isCompleted, // Pertahankan status complete
      );

      // 1. Update ke Firebase
      await firestoreDataSource.updateTask(updatedTask);
      // 2. Update UI Lokal
      _tasks[index] = updatedTask;
      _tasks.refresh();
    }
  }

  @override
  Future<void> toggleTaskCompleted(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      var task = _tasks[index];
      task.isCompleted = !task.isCompleted; // Toggle status

      // 1. Update ke Firebase
      await firestoreDataSource.updateTask(task);
      // 2. Update UI Lokal
      _tasks[index] = task;
      _tasks.refresh();
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    // 1. Hapus dari Firebase
    await firestoreDataSource.deleteTask(id);
    // 2. Hapus dari UI Lokal
    _tasks.removeWhere((t) => t.id == id);
    _tasks.refresh();
  }

  // Di TodoRepositoryImpl:
  @override
  Future<void> deleteAllTasks() async {
    await firestoreDataSource.deleteAllTasks();
    _tasks.clear(); // Hapus lokal
    _tasks.refresh();
  }

  // --- BAGIAN KATEGORI & HITUNGAN (TETAP SAMA) ---
  @override
  RxList<CategoryModel> getCategories() => _categories;

  @override
  CategoryModel getCategoryById(String id) {
    return _categories.firstWhere(
      (c) => c.id == id,
      orElse: () =>
          CategoryModel(id: '0', name: 'Umum', colorValue: 0xFF9E9E9E),
    );
  }

  @override
  Future<void> addCategory({required String name, required Color color}) async {
    // Logika tambah kategori (bisa disimpan lokal/firebase)
  }

  @override
  int getTasksCompletedToday() {
    final now = DateTime.now();
    return _tasks
        .where(
          (t) =>
              t.isCompleted &&
              t.startTime.year == now.year &&
              t.startTime.month == now.month &&
              t.startTime.day == now.day,
        )
        .length;
  }

  @override
  int getTotalTasksToday() {
    final now = DateTime.now();
    return _tasks
        .where(
          (t) =>
              t.startTime.year == now.year &&
              t.startTime.month == now.month &&
              t.startTime.day == now.day,
        )
        .length;
  }
}
