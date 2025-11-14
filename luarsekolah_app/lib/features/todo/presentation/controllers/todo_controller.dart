// lib/features/home/todo_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
// Import Use Cases
import 'package:luarsekolah_app/features/todo/domain/usecases/add_todo_category.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/add_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/delete_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/edit_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_todo_categories.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_todo_category_by_id.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_tasks.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_tasks_completed_today.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_total_tasks_today.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/toggle_task_completed.dart';
// Import UI
import 'package:luarsekolah_app/features/todo/presentation/widgets/dialog_add_task.dart';

class TodoController extends GetxController {
  // 1. Deklarasikan semua "Resep" (Use Cases) yang kita butuhkan
  final GetTasksUseCase getTasksUseCase;
  final GetTodoCategoriesUseCase getCategoriesUseCase;
  final AddTaskUseCase addTaskUseCase;
  final EditTaskUseCase editTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;
  final ToggleTaskCompletedUseCase toggleTaskCompletedUseCase;
  final GetTasksCompletedTodayUseCase getTasksCompletedTodayUseCase;
  final GetTotalTasksTodayUseCase getTotalTasksTodayUseCase;
  final GetTodoCategoryByIdUseCase getCategoryByIdUseCase;

  // 2. Buat konstruktor untuk menerima Use Cases (Dependency Injection)
  TodoController({
    required this.getTasksUseCase,
    required this.getCategoriesUseCase,
    required this.addTaskUseCase,
    required this.editTaskUseCase,
    required this.deleteTaskUseCase,
    required this.toggleTaskCompletedUseCase,
    required this.getTasksCompletedTodayUseCase,
    required this.getTotalTasksTodayUseCase,
    required this.getCategoryByIdUseCase,
  });

  // ----- STATE UI (Tetap Sama) -----
  final selectedDate = DateTime.now().obs;
  final completedToday = 0.obs;
  final totalToday = 0.obs;
  final progress = 0.0.obs;
  final filteredTasks = <TaskModel>[].obs;
  String get formattedTodayDate =>
      DateFormat('d MMMM, yyyy', 'id_ID').format(DateTime.now());

  // --- Ambil 'tasks' dan 'categories' dari Use Case ---
  late final RxList<TaskModel> allTasks;
  late final RxList<CategoryModel> allCategories;

  @override
  void onInit() {
    super.onInit();
    // 3. Panggil Use Case untuk mendapatkan 'tasks' dan 'categories'
    allTasks = getTasksUseCase();
    allCategories = getCategoriesUseCase();

    // 4. Dengarkan perubahan pada 'allTasks'
    ever(allTasks, (_) {
      _updateAllData();
    });
    _updateAllData();
  }

  void _updateAllData() {
    _updateSummary();
    _filterTasksForSelectedDate();
  }

  void _updateSummary() {
    // 5. Panggil Use Case untuk logika bisnis
    completedToday.value = getTasksCompletedTodayUseCase();
    totalToday.value = getTotalTasksTodayUseCase();
    if (totalToday.value == 0) {
      progress.value = 0.0;
    } else {
      progress.value = completedToday.value / totalToday.value;
    }
  }

  void changeSelectedDate(DateTime newDate) {
    selectedDate.value = newDate;
    _filterTasksForSelectedDate();
  }

  void _filterTasksForSelectedDate() {
    final filtered = allTasks.where((task) {
      final taskDate = task.startTime;
      final selected = selectedDate.value;
      return taskDate.day == selected.day &&
          taskDate.month == selected.month &&
          taskDate.year == selected.year;
    }).toList();
    filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    filteredTasks.value = filtered;
  }

  // 6. Panggil Use Case untuk Aksi
  void showAddTaskDialog({TaskModel? taskToEdit}) {
    Get.dialog(
      AddTaskDialog(
        taskToEdit: taskToEdit,
        onTaskSaved: (id, title, startTime, endTime, categoryId) {
          if (id == null) {
            addTaskUseCase(
              title: title,
              startTime: startTime,
              endTime: endTime,
              categoryId: categoryId,
            );
          } else {
            editTaskUseCase(
              id: id,
              title: title,
              startTime: startTime,
              endTime: endTime,
              categoryId: categoryId,
            );
          }
        },
      ),
    );
  }
}
