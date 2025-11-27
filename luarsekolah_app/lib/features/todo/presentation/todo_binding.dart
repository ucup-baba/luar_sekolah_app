// lib/features/todo/presentation/todo_binding.dart
import 'package:get/get.dart';

// Import Data & Domain
import 'package:luarsekolah_app/features/todo/data/repositories/todo_repository_impl.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

// Import Use Cases (Gunakan Alias jika perlu, tapi di file terpisah biasanya aman)
import 'package:luarsekolah_app/features/todo/domain/usecases/add_todo_category.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/add_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/delete_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/edit_task.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_todo_categories.dart';
// ... import use case lainnya (GetCategoryById, dll) ...
// Pastikan import GetTodoCategoryByIdUseCase jika Anda sudah rename
import 'package:luarsekolah_app/features/todo/domain/usecases/get_tasks.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_tasks_completed_today.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_total_tasks_today.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/toggle_task_completed.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/get_todo_category_by_id.dart';
import 'package:luarsekolah_app/features/todo/domain/usecases/delete_all_tasks.dart';
// Import Controller
import 'package:luarsekolah_app/features/todo/presentation/controllers/todo_controller.dart';

// Import DataSource (API & Local)
import 'package:luarsekolah_app/features/todo/data/datasources/todo_local_datasource.dart';
import 'package:luarsekolah_app/features/todo/data/datasources/todo_firestore_datasource.dart';

class TodoBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Data Source (GANTI KE FIRESTORE)
    Get.lazyPut(() => TodoFirestoreDataSource());

    // 2. Repository (INJECT FIRESTORE)
    Get.lazyPut<TodoRepository>(
      () => TodoRepositoryImpl(firestoreDataSource: Get.find()),
    );

    // 3. Use Cases
    Get.lazyPut(() => GetTasksUseCase(Get.find()));
    Get.lazyPut(() => GetTodoCategoriesUseCase(Get.find()));
    Get.lazyPut(() => AddTaskUseCase(Get.find()));
    Get.lazyPut(() => EditTaskUseCase(Get.find()));
    Get.lazyPut(() => DeleteTaskUseCase(Get.find()));
    Get.lazyPut(() => ToggleTaskCompletedUseCase(Get.find()));
    Get.lazyPut(() => AddTodoCategoryUseCase(Get.find()));
    Get.lazyPut(() => GetTasksCompletedTodayUseCase(Get.find()));
    Get.lazyPut(() => GetTotalTasksTodayUseCase(Get.find()));
    Get.lazyPut(() => DeleteAllTasksUseCase(Get.find()));
    // Jika Anda sudah rename class-nya, gunakan nama baru
    Get.lazyPut(() => GetTodoCategoryByIdUseCase(Get.find()));

    // 4. Controller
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
        addCategoryUseCase: Get.find(),
        deleteAllTasksUseCase: Get.find(),
      ),
    );
  }
}
