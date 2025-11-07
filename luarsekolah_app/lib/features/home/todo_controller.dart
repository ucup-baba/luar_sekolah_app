// lib/features/home/todo_controller.dart

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:luarsekolah_app/models/task_model.dart';
import 'package:luarsekolah_app/service/todo_service.dart';
import 'package:luarsekolah_app/service/user_service.dart';
import 'package:luarsekolah_app/features/home/widgets/dialog_add_task.dart'; // Kita akan buat ini

class TodoController extends GetxController {
  final TodoService todoService = Get.find();
  final UserService userService = Get.find();

  // ----- STATE UI -----
  final selectedDate = DateTime.now().obs;

  // ----- STATE SUMMARY -----
  final completedToday = 0.obs;
  final totalToday = 0.obs;
  final progress = 0.0.obs;

  // ----- STATE LIST TUGAS -----
  // Ini adalah daftar tugas yang sudah difilter berdasarkan tanggal
  final filteredTasks = <TaskModel>[].obs;

  // Getter untuk tanggal yang diformat
  String get formattedTodayDate =>
      DateFormat('d MMMM, yyyy', 'id_ID').format(DateTime.now());

  @override
  void onInit() {
    super.onInit();
    // Inisialisasi listener
    // 'ever' akan selalu berjalan setiap kali 'todoService.tasks' berubah
    ever(todoService.tasks, (_) {
      _updateAllData(); // Perbarui summary dan list
    });
    // Panggil sekali saat inisialisasi
    _updateAllData();
  }

  void _updateAllData() {
    _updateSummary();
    _filterTasksForSelectedDate();
  }

  // --- LOGIKA SUMMARY ---
  void _updateSummary() {
    completedToday.value = todoService.getTasksCompletedToday();
    totalToday.value = todoService.getTotalTasksToday();
    if (totalToday.value == 0) {
      progress.value = 0.0;
    } else {
      progress.value = completedToday.value / totalToday.value;
    }
  }

  // --- LOGIKA FILTER TUGAS ---
  void changeSelectedDate(DateTime newDate) {
    selectedDate.value = newDate;
    _filterTasksForSelectedDate();
  }

  void _filterTasksForSelectedDate() {
    final allTasks = todoService.tasks;
    final filtered = allTasks.where((task) {
      final taskDate = task.startTime;
      final selected = selectedDate.value;
      // Filter berdasarkan hari, bulan, dan tahun
      return taskDate.day == selected.day &&
          taskDate.month == selected.month &&
          taskDate.year == selected.year;
    }).toList();

    // Urutkan berdasarkan jam
    filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    filteredTasks.value = filtered;
  }

  // --- AKSI ---
  void showAddTaskDialog({TaskModel? taskToEdit}) {
    // <-- Terima task opsional
    Get.dialog(
      AddTaskDialog(
        taskToEdit: taskToEdit, // <-- Kirim task ke dialog
        onTaskSaved: (id, title, startTime, endTime, categoryId) {
          if (id == null) {
            // Jika ID null, ini adalah TUGAS BARU
            todoService.addTask(
              title: title,
              startTime: startTime,
              endTime: endTime,
              categoryId: categoryId,
            );
          } else {
            // Jika ID ada, ini adalah EDIT
            todoService.editTask(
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
