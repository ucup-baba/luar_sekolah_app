// lib/features/todo/presentation/controllers/todo_controller.dart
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
import 'package:luarsekolah_app/features/todo/domain/usecases/delete_all_tasks.dart';
// UI & Services
import 'package:luarsekolah_app/features/todo/presentation/widgets/dialog_add_task.dart';
import 'package:luarsekolah_app/services/notification_service.dart';

class TodoController extends GetxController {
  // --- USE CASES ---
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
  final DeleteAllTasksUseCase deleteAllTasksUseCase;
  final NotificationService _notificationService = Get.find();
  final isCalendarVisible = true.obs; // Default-nya tampil (true)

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
    required this.deleteAllTasksUseCase,
  });

  // --- STATE UI ---
  final selectedDate = DateTime.now().obs;
  final completedToday = 0.obs;
  final totalToday = 0.obs;
  final progress = 0.0.obs;
  final filteredTasks = <TaskModel>[].obs;

  String get formattedTodayDate =>
      DateFormat('d MMMM, yyyy', 'id_ID').format(DateTime.now());

  // --- STATE LAZY LOADING (BARU) ---
  final ScrollController scrollController =
      ScrollController(); // <-- INI YANG HILANG TADI
  final RxList<TaskModel> allTasks = <TaskModel>[].obs; // List utama
  late final RxList<CategoryModel> allCategories;

  final isLoadingMore = false.obs;
  final hasMoreData = true.obs;
  final int _limit = 10; // Jumlah data per load

  @override
  void onInit() {
    super.onInit();

    // 1. Pasang Listener Scroll
    scrollController.addListener(_scrollListener);

    // 2. Load Kategori (biasanya sedikit, jadi load semua langsung)
    allCategories = getCategoriesUseCase();

    // 3. Load Data Awal (Batch Pertama)
    _loadInitialData();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  // --- LOGIKA LAZY LOADING ---

  void _scrollListener() {
    // Jika scroll sudah mentok bawah DAN tidak sedang loading DAN masih ada data
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent &&
        !isLoadingMore.value &&
        hasMoreData.value) {
      _loadMoreTasks();
    }
  }

  Future<void> _loadInitialData() async {
    isLoadingMore.value = true; // Tampilkan loading awal jika perlu

    // Ambil data batch pertama
    final newTasks = await getTasksUseCase(limit: _limit);

    allTasks.assignAll(newTasks); // Ganti isi list

    // Cek apakah data habis
    if (newTasks.length < _limit)
      hasMoreData.value = false;
    else
      hasMoreData.value = true;

    _updateAllData();
    isLoadingMore.value = false;
  }

  Future<void> _loadMoreTasks() async {
    isLoadingMore.value = true;

    // Ambil tugas terakhir sebagai penanda
    final lastTask = allTasks.isNotEmpty ? allTasks.last : null;

    // Ambil batch berikutnya
    final newTasks = await getTasksUseCase(limit: _limit, lastTask: lastTask);

    if (newTasks.isNotEmpty) {
      allTasks.addAll(newTasks); // Tambahkan ke bawah
      _filterTasksForSelectedDate(); // Refresh tampilan
    } else {
      hasMoreData.value = false; // Data habis
    }

    isLoadingMore.value = false;
  }

  // --- HELPER UPDATE ---

  void _updateAllData() {
    _updateSummary();
    _filterTasksForSelectedDate();
  }

  void _updateSummary() {
    // Catatan: GetTasksCompletedToday mungkin perlu disesuaikan di repository
    // untuk menghitung dari server atau lokal, tapi untuk sekarang biarkan dulu.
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
    // Saat ganti tanggal, kita filter dari data yang SUDAH ada di memori (allTasks).
    // Idealnya untuk Lazy Loading tanggal berbeda, kita harus query ulang ke API,
    // tapi untuk simplifikasi kita filter lokal dulu.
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

  // --- AKSI ---
  void showAddTaskDialog({TaskModel? taskToEdit}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.dialog(
        AddTaskDialog(
          taskToEdit: taskToEdit,
          onTaskSaved: (id, title, startTime, endTime, categoryId) async {
            if (id == null) {
              await addTaskUseCase(
                title: title,
                startTime: startTime,
                endTime: endTime,
                categoryId: categoryId,
              );
              _notificationService.showLocalNotification(
                title: "Catatan Baru",
                body: "Catatan baru telah berhasil ditambahkan!",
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
            // Refresh data setelah tambah/edit
            _loadInitialData();
          },
        ),
      );
    });
  }

  void toggleCalendar() {
    isCalendarVisible.toggle(); // Mengubah true jadi false, dan sebaliknya
  }

  // --- FUNGSI TAMBAHAN UNTUK TESTING (HAPUS NANTI) ---
  // --- FUNGSI GENERATOR CERDAS ---
  Future<void> generateDummyData() async {
    Get.showOverlay(
      asyncFunction: () async {
        final today = DateTime.now();

        // 1. Hitung Start Index
        // Cari judul tugas terakhir yang dimulai dengan "Tugas Otomatis #"
        // agar kita bisa melanjutkannya, bukan mengulangnya.
        int startIndex = 1;
        if (allTasks.isNotEmpty) {
          final autoTasks = allTasks
              .where((t) => t.title.startsWith("Tugas Otomatis #"))
              .toList();

          if (autoTasks.isNotEmpty) {
            // Cari angka terbesar yang sudah ada
            // Contoh: "Tugas Otomatis #20" -> ambil 20
            final lastNum = autoTasks
                .map((t) => int.tryParse(t.title.split('#').last) ?? 0)
                .reduce((curr, next) => curr > next ? curr : next);

            startIndex = lastNum + 1;
          }
        }

        // 2. Loop dari Start Index
        for (int i = 0; i < 20; i++) {
          // Buat 20 tugas baru
          final currentIndex = startIndex + i;

          final start = DateTime(
            today.year,
            today.month,
            today.day,
            8,
            0,
          ).add(Duration(minutes: i * 30));
          final end = start.add(Duration(minutes: 30));

          await addTaskUseCase(
            title: "Tugas Otomatis #$currentIndex", // Gunakan Index Baru
            startTime: start,
            endTime: end,
            categoryId: "1",
          );
        }

        await _loadInitialData();
      },
      loadingWidget: Center(
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 10),
              Text(
                "Sedang membuat tugas...",
                style: TextStyle(
                  decoration: TextDecoration.none,
                  color: Colors.black,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Get.snackbar(
      "Selesai",
      "Data Dummy berhasil ditambahkan!",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // --- FUNGSI HAPUS SEMUA ---
  void confirmDeleteAll() {
    Get.dialog(
      AlertDialog(
        title: Text("Hapus Semua Tugas?"),
        content: Text(
          "Tindakan ini tidak dapat dibatalkan. Semua tugas Anda akan hilang permanen.",
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Get.back(); // Tutup dialog

              // Tampilkan Loading
              Get.showOverlay(
                asyncFunction: () async {
                  await deleteAllTasksUseCase(); // Panggil Use Case
                  await _loadInitialData(); // Refresh
                },
                loadingWidget: Center(child: CircularProgressIndicator()),
              );

              Get.snackbar(
                "Terhapus",
                "Semua tugas berhasil dihapus.",
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            },
            child: Text("Ya, Hapus Semua"),
          ),
        ],
      ),
    );
  }
}
