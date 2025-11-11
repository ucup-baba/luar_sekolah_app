// lib/features/home/home_binding.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/todo/data/repositories/todo_repository_impl.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/add_category.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/add_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/delete_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/edit_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_categories.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_category_by_id.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_tasks.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_tasks_completed_today.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_total_tasks_today.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/toggle_task_completed.dart';
import 'package:luarsekolah_app/features/home/akun_controller.dart';
import 'package:luarsekolah_app/features/home/home_controller.dart';
import 'package:luarsekolah_app/features/home/kelas_controller.dart';
import 'package:luarsekolah_app/features/home/todo_controller.dart';
import 'kelasku_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // === CONTROLLER LAMA (Tetap ada) ===
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<AkunController>(() => AkunController());
    Get.lazyPut<KelasController>(() => KelasController());
    Get.lazyPut<KelaskuController>(() => KelaskuController());
    // === ARSITEKTUR BARU UNTUK TODO ===

    // 1. Daftarkan "Pekerja" (Implementation) sebagai "Kontrak" (Interface)
    // GetX akan membuat TodoRepositoryImpl saat TodoRepository diminta
    Get.lazyPut<TodoRepository>(() => TodoRepositoryImpl());

    // 2. Daftarkan semua "Resep" (Use Cases)
    // GetX akan otomatis meng-inject 'TodoRepository' ke dalamnya
    Get.lazyPut(() => GetTasksUseCase(Get.find()));
    Get.lazyPut(() => GetCategoriesUseCase(Get.find()));
    Get.lazyPut(() => AddTaskUseCase(Get.find()));
    Get.lazyPut(() => EditTaskUseCase(Get.find()));
    Get.lazyPut(() => DeleteTaskUseCase(Get.find()));
    Get.lazyPut(() => ToggleTaskCompletedUseCase(Get.find()));
    Get.lazyPut(() => AddCategoryUseCase(Get.find()));
    Get.lazyPut(() => GetCategoryByIdUseCase(Get.find()));
    Get.lazyPut(() => GetTasksCompletedTodayUseCase(Get.find()));
    Get.lazyPut(() => GetTotalTasksTodayUseCase(Get.find()));

    // 3. Daftarkan Controller ToDo
    // Controller ini akan mengambil semua Use Case yang dia butuhkan
    Get.lazyPut<TodoController>(
      () => TodoController(
        getTasksUseCase: Get.find(),
        getCategoriesUseCase: Get.find(),
        addTaskUseCase: Get.find(),
        editTaskUseCase: Get.find(),
        deleteTaskUseCase: Get.find(),
        toggleTaskCompletedUseCase: Get.find(),
        getTasksCompletedTodayUseCase: Get.find(),
        getTotalTasksTodayUseCase: Get.find(),
        getCategoryByIdUseCase: Get.find(),
      ),
    );
  }
}
