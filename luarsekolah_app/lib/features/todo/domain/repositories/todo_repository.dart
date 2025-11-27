// lib/domain/todo/repositories/todo_repository.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Kita butuh GetX untuk RxList (state)
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';

abstract class TodoRepository {
  // --- KONTRAK UNTUK STATE ---
  // Kita butuh "aliran" data (Stream) dari List tugas dan kategori
  Future<List<TaskModel>> getTasks({int limit = 10, TaskModel? lastTask});
  RxList<CategoryModel> getCategories();

  // --- KONTRAK UNTUK KATEGORI ---
  Future<void> addCategory({required String name, required Color color});
  CategoryModel getCategoryById(String id);

  // --- KONTRAK UNTUK TUGAS ---
  Future<void> addTask({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  });

  Future<void> editTask({
    required String id,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  });

  Future<void> deleteTask(String id);
  Future<void> toggleTaskCompleted(String id);
  // Di interface TodoRepository:
  Future<void> deleteAllTasks();

  // --- KONTRAK UNTUK LOGIKA BISNIS ---
  int getTasksCompletedToday();
  int getTotalTasksToday();
}
