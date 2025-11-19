// lib/features/home/todo_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// Entities
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';

// Use Cases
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

// UI
import 'package:luarsekolah_app/features/todo/presentation/widgets/dialog_add_task.dart';

// Notification
import 'package:luarsekolah_app/services/notification_service.dart';

class TodoController extends GetxController {
  // Semua Use Cases
  final GetTasksUseCase getTasksUseCase;
  final GetTodoCategoriesUseCase getCategoriesUseCase;
  final AddTaskUseCase addTaskUseCase;
  final EditTaskUseCase editTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;
  final ToggleTaskCompletedUseCase toggleTaskCompletedUseCase;
  final GetTasksCompletedTodayUseCase getTasksCompletedTodayUseCase;
  final GetTotalTasksTodayUseCase getTotalTasksTodayUseCase;
  final GetTodoCategoryByIdUseCase getCategoryByIdUseCase;
  final AddTodoCategoryUseCase addCategoryUseCase;

  // Service Notifikasi
  final NotificationService _notificationService = Get.find();

  // Konstruktor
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
    required this.addCategoryUseCase,
  });

  // STATE
  final selectedDate = DateTime.now().obs;
  final completedToday = 0.obs;
  final totalToday = 0.obs;
  final progress = 0.0.obs;

  final filteredTasks = <TaskModel>[].obs;

  String get formattedTodayDate =>
      DateFormat('d MMMM, yyyy', 'id_ID').format(DateTime.now());

  late final RxList<TaskModel> allTasks;
  late final RxList<CategoryModel> allCategories;

  @override
  void onInit() {
    super.onInit();

    // Ambil data dari use cases
    allTasks = getTasksUseCase();
    allCategories = getCategoriesUseCase();

    // Listen perubahan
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

  // FIX — SUPAYA TIDAK ERROR OVERLAY: pakai post-frame callback
  void showAddTaskDialog({TaskModel? taskToEdit}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.dialog(
        AddTaskDialog(
          taskToEdit: taskToEdit,
          onTaskSaved: (id, title, startTime, endTime, categoryId) async {
            if (id == null) {
              // Tambah tugas baru
              await addTaskUseCase(
                title: title,
                startTime: startTime,
                endTime: endTime,
                categoryId: categoryId,
              );

              // Notifikasi lokal
              _notificationService.showLocalNotification(
                title: "Catatan Baru",
                body: "Catatan baru telah berhasil ditambahkan!",
              );
            } else {
              // Edit tugas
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
    });
  }
}
