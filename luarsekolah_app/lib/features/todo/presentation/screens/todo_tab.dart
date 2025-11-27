// lib/features/home/widgets/todo_tab.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:luarsekolah_app/features/todo/presentation/controllers/todo_controller.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/delete_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/toggle_task_completed.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_todo_category_by_id.dart';

class TodoTab extends GetView<TodoController> {
  const TodoTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Kita panggil TodoService di sini juga untuk delete/toggle
    final DeleteTaskUseCase deleteTaskUseCase = Get.find();
    final ToggleTaskCompletedUseCase toggleTaskCompletedUseCase = Get.find();
    final GetTodoCategoryByIdUseCase getCategoryByIdUseCase = Get.find();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFF5667FD), // Warna ungu
        elevation: 0,
        title: Text('ToDo List', style: TextStyle(color: Colors.white)),
        // --- TAMBAHKAN TOMBOL RAHASIA INI ---
        actions: [
          IconButton(
            icon: Icon(Icons.bug_report, color: Colors.white), // Ikon Debug
            onPressed: () {
              // Panggil fungsi generator tadi
              controller.generateDummyData();
            },
          ),
          IconButton(
            icon: Icon(Icons.delete_forever, color: Colors.white),
            onPressed: controller.confirmDeleteAll,
          ),
        ],
        // ------------------------------------
      ),
      body: Column(
        children: [
          // --- 1. Header Summary ---
          _buildHeader(),

          // --- 2. Kalender ---
          Obx(() {
            // Jika true, tampilkan kalender. Jika false, tampilkan kotak kosong (SizedBox).
            if (controller.isCalendarVisible.value) {
              return _buildCalendar();
            } else {
              return SizedBox.shrink(); // Widget kosong (hilang)
            }
          }),

          // --- 3. Daftar Tugas ---
          Expanded(
            child: Obx(() {
              // Gabungkan list tugas + 1 item loading di bawah (jika perlu)
              return ListView.builder(
                controller: controller.scrollController, // 1. PASANG INI
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                // Jumlah item + 1 untuk loader bawah
                itemCount: controller.filteredTasks.length + 1,
                itemBuilder: (context, index) {
                  // Cek apakah ini item terakhir (Loader)
                  if (index == controller.filteredTasks.length) {
                    return Obx(
                      () => controller.isLoadingMore.value
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : SizedBox.shrink(),
                    );
                  }

                  final task = controller.filteredTasks[index];
                  final category = getCategoryByIdUseCase(task.categoryId);
                  // --- MODIFIKASI: Gunakan Dismissible ---
                  return Dismissible(
                    key: Key(task.id), // Kunci unik
                    // Latar belakang (Geser Kiri -> Hapus)
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerLeft,
                      padding: EdgeInsets.only(left: 20),
                      margin: EdgeInsets.only(bottom: 12),
                      child: Icon(Icons.delete, color: Colors.white),
                    ),

                    // Latar belakang sekunder (Geser Kanan -> Selesai)
                    secondaryBackground: Container(
                      color: Colors.green,
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.only(right: 20),
                      margin: EdgeInsets.only(bottom: 12),
                      child: Icon(Icons.check, color: Colors.white),
                    ),

                    // Aksi saat digeser
                    confirmDismiss: (direction) async {
                      if (direction == DismissDirection.startToEnd) {
                        // Geser Kanan (Selesai)
                        toggleTaskCompletedUseCase(task.id);
                        Get.snackbar(
                          'Selesai',
                          'Tugas ditandai selesai.',
                          duration: Duration(seconds: 2),
                        );
                        return false; // <-- Jangan hilangkan card saat toggle
                      } else {
                        // Geser Kiri (Hapus)
                        // Tampilkan konfirmasi
                        bool? confirm = await Get.dialog<bool>(
                          AlertDialog(
                            title: Text('Hapus Tugas'),
                            content: Text(
                              'Anda yakin ingin menghapus tugas ini?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(result: false),
                                child: Text('Batal'),
                              ),
                              ElevatedButton(
                                onPressed: () => Get.back(result: true),
                                child: Text('Hapus'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        );
                        return confirm ?? false; // Hapus jika confirm = true
                      }
                    },
                    onDismissed: (direction) {
                      if (direction == DismissDirection.endToStart) {
                        deleteTaskUseCase(task.id);
                        Get.snackbar(
                          'Terhapus',
                          'Tugas berhasil dihapus.',
                          duration: Duration(seconds: 2),
                        );
                      }
                    },

                    // Kartu tugas
                    child: _buildTaskCard(
                      task,
                      category,
                      toggleTaskCompletedUseCase,
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.showAddTaskDialog,
        backgroundColor: Color(0xFF5667FD),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      color: Color(0xFF5667FD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- BARIS JUDUL & TOMBOL TOGGLE ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              // Tombol Toggle
              Obx(
                () => IconButton(
                  onPressed: controller.toggleCalendar,
                  icon: Icon(
                    // Ganti ikon sesuai status: kalau visible -> panah atas, kalau hidden -> icon kalender
                    controller.isCalendarVisible.value
                        ? Icons.keyboard_arrow_up
                        : Icons.calendar_month,
                    color: Colors.white,
                  ),
                  tooltip: controller.isCalendarVisible.value
                      ? "Sembunyikan Kalender"
                      : "Tampilkan Kalender",
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            controller.formattedTodayDate,
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
          SizedBox(height: 12),
          // Summary (Sesuai permintaan)
          Obx(
            () => Text(
              '${controller.completedToday.value} dari ${controller.totalToday.value} tugas hari ini selesai',
              style: TextStyle(fontSize: 14, color: Colors.white),
            ),
          ),
          SizedBox(height: 8),
          // Progress Bar
          Obx(
            () => LinearProgressIndicator(
              value: controller.progress.value,
              backgroundColor: Colors.white30,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      color: Colors.white,
      child: Obx(
        () => TableCalendar(
          locale: 'id_ID', // Gunakan lokal Indonesia
          firstDay: DateTime.now().subtract(Duration(days: 365)),
          lastDay: DateTime.now().add(Duration(days: 365)),
          focusedDay: controller.selectedDate.value,
          selectedDayPredicate: (day) =>
              isSameDay(controller.selectedDate.value, day),
          onDaySelected: (selectedDay, focusedDay) {
            controller.changeSelectedDate(selectedDay);
          },
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Colors.grey[300],
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Color(0xFF5667FD), // Warna ungu
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: HeaderStyle(
            titleCentered: true,
            formatButtonVisible: false, // Sembunyikan tombol "2 Weeks"
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(
    TaskModel task,
    CategoryModel category,
    ToggleTaskCompletedUseCase toggleTaskCompletedUseCase,
  ) {
    final String startTime = DateFormat('HH:mm').format(task.startTime);
    final String endTime = DateFormat('HH:mm').format(task.endTime);

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        onTap: () {
          controller.showAddTaskDialog(taskToEdit: task);
        },
        // Checkbox
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (value) => toggleTaskCompletedUseCase(task.id),
          activeColor: Color(0xFF5667FD),
        ),
        // Judul & Kategori
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.isCompleted ? Colors.grey : Colors.black,
          ),
        ),

        subtitle: Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                category.name,
                style: TextStyle(color: category.color, fontSize: 12),
              ),
            ),
          ],
        ),
        // Waktu & Tombol Hapus
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$startTime - $endTime', // <-- Tampilkan rentang waktu
              style: TextStyle(
                fontSize: 12,
                color: task.isCompleted ? Colors.grey : Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Icon(
              Icons.edit_note,
              color: Colors.grey[400],
              size: 18,
            ), // Ikon edit
          ],
        ),
      ),
    );
  }
}
