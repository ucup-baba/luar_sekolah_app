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
  const TodoTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Kita panggil TodoService di sini juga untuk delete/toggle
    final DeleteTaskUseCase deleteTaskUseCase = Get.find();
    final ToggleTaskCompletedUseCase toggleTaskCompletedUseCase = Get.find();
    final GetTodoCategoryByIdUseCase getCategoryByIdUseCase = Get.find();

    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Todo List',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(Icons.filter_list, color: Colors.grey[700]),
              onPressed: () {
                Get.snackbar("Info", "Filter belum diimplementasikan.");
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- 1. Header Summary ---
          _buildHeader(),

          // --- 2. Kalender ---
          _buildCalendar(),

          // --- 3. Daftar Tugas ---
          Expanded(
            child: Obx(() {
              if (controller.filteredTasks.isEmpty) {
                return _buildEmptyState();
              }
              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                itemCount: controller.filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = controller.filteredTasks[index];
                  final category = getCategoryByIdUseCase(task.categoryId);

                  // --- MODIFIKASI: Gunakan Dismissible ---
                  return Dismissible(
                    key: Key(task.id),
                    background: Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: EdgeInsets.only(left: 20),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Selesai',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    secondaryBackground: Container(
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.only(right: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Hapus',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.delete, color: Colors.white),
                        ],
                      ),
                    ),

                    confirmDismiss: (direction) async {
                      if (direction == DismissDirection.startToEnd) {
                        toggleTaskCompletedUseCase(task.id);
                        try {
                          if (Get.context != null && Get.overlayContext != null) {
                            Get.snackbar(
                              'Selesai',
                              'Tugas ditandai selesai.',
                              duration: Duration(seconds: 2),
                              backgroundColor: Colors.green,
                              colorText: Colors.white,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        } catch (e) {
                          debugPrint('Error showing snackbar: $e');
                        }
                        return false;
                      } else {
                        bool? confirm = await Get.dialog<bool>(
                          AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: Text(
                              'Hapus Tugas',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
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
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text('Hapus'),
                              ),
                            ],
                          ),
                        );
                        return confirm ?? false;
                      }
                    },
                    onDismissed: (direction) async {
                      if (direction == DismissDirection.endToStart) {
                        deleteTaskUseCase(task.id);
                        await Future.delayed(Duration(milliseconds: 200));
                        try {
                          if (Get.context != null && Get.overlayContext != null) {
                            Get.snackbar(
                              'Terhapus',
                              'Tugas berhasil dihapus.',
                              duration: Duration(seconds: 2),
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        } catch (e) {
                          debugPrint('Error showing snackbar: $e');
                        }
                      }
                    },

                    child: _buildTaskCard(
                      task,
                      category,
                      toggleTaskCompletedUseCase,
                      deleteTaskUseCase,
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0xFF667EEA).withValues(alpha: 0.3),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: controller.showAddTaskDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          heroTag: "todo_fab", // Unique hero tag
          child: Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      height: 110, // Further reduced to prevent overflow
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hari Ini',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      controller.formattedTodayDate,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.calendar_today,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),

          // Progress Card
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Progress Hari Ini',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Obx(
                      () => Text(
                        '${controller.completedToday.value}/${controller.totalToday.value}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Obx(
                  () => Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: controller.progress.value.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white,
                              Colors.white.withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 2),
                Obx(
                  () => Text(
                    '${(controller.progress.value * 100).round()}% selesai',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Color(0xFF667EEA),
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Belum ada tugas',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tambahkan tugas pertama Anda hari ini',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ElevatedButton.icon(
              icon: Icon(Icons.add, color: Colors.white),
              label: Text(
                'Tambah Tugas',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: controller.showAddTaskDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      height: 280, // Fixed height for calendar
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Obx(
        () => TableCalendar(
          locale: 'id_ID',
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
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              shape: BoxShape.circle,
            ),
            weekendTextStyle: TextStyle(color: Colors.grey[600]),
            defaultTextStyle: TextStyle(color: Colors.black87),
            outsideTextStyle: TextStyle(color: Colors.grey[400]),
            cellMargin: EdgeInsets.all(2),
          ),
          headerStyle: HeaderStyle(
            titleCentered: true,
            formatButtonVisible: false,
            titleTextStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            headerMargin: EdgeInsets.only(bottom: 4),
            leftChevronIcon: Icon(
              Icons.chevron_left,
              color: Color(0xFF667EEA),
              size: 20,
            ),
            rightChevronIcon: Icon(
              Icons.chevron_right,
              color: Color(0xFF667EEA),
              size: 20,
            ),
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
            weekendStyle: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
          rowHeight: 28,
          calendarFormat: CalendarFormat.month,
        ),
      ),
    );
  }

  Widget _buildTaskCard(
    TaskModel task,
    CategoryModel category,
    ToggleTaskCompletedUseCase toggleTaskCompletedUseCase,
    DeleteTaskUseCase deleteTaskUseCase,
  ) {
    final String startTime = DateFormat('HH:mm').format(task.startTime);
    final String endTime = DateFormat('HH:mm').format(task.endTime);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: task.isCompleted ? Colors.grey[50] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: task.isCompleted ? Colors.grey[200]! : Colors.grey[100]!,
          width: 1,
        ),
        boxShadow: task.isCompleted
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: ListTile(
        onTap: () {
          controller.showAddTaskDialog(taskToEdit: task);
        },
        contentPadding: EdgeInsets.all(16),
        leading: GestureDetector(
          onTap: () {
            // Simpan status sebelum toggle
            final wasCompleted = task.isCompleted;
            toggleTaskCompletedUseCase(task.id);
            // Tampilkan snackbar dengan aman
            try {
              if (Get.context != null && Get.overlayContext != null) {
                Get.snackbar(
                  wasCompleted ? 'Dibatalkan' : 'Selesai',
                  wasCompleted ? 'Tugas ditandai belum selesai.' : 'Tugas ditandai selesai.',
                  duration: Duration(seconds: 2),
                  backgroundColor: wasCompleted ? Colors.orange : Colors.green,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            } catch (e) {
              debugPrint('Error showing snackbar: $e');
            }
          },
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: task.isCompleted ? Colors.green : Colors.grey[300]!,
                width: 2,
              ),
              color: task.isCompleted ? Colors.green : Colors.transparent,
            ),
            child: task.isCompleted
                ? Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: task.isCompleted ? Colors.grey[500] : Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: category.color.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  category.name,
                  style: TextStyle(
                    color: category.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Icon(Icons.access_time, size: 16, color: Colors.grey[500]),
              SizedBox(width: 4),
              Text(
                '$startTime - $endTime',
                style: TextStyle(
                  fontSize: 12,
                  color: task.isCompleted ? Colors.grey[400] : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.red[400], size: 20),
              onPressed: () async {
                bool? confirm = await Get.dialog<bool>(
                  AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      'Hapus Tugas',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  deleteTaskUseCase(task.id);
                  await Future.delayed(Duration(milliseconds: 200));
                  try {
                    if (Get.context != null && Get.overlayContext != null) {
                      Get.snackbar(
                        'Terhapus',
                        'Tugas berhasil dihapus.',
                        duration: Duration(seconds: 2),
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  } catch (e) {
                    debugPrint('Error showing snackbar: $e');
                  }
                }
              },
            ),
            SizedBox(width: 4),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.edit_outlined, color: Colors.grey[600], size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
