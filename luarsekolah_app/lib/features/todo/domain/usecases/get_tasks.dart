// lib/domain/todo/usecases/get_tasks.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class GetTasksUseCase {
  final TodoRepository repository;

  GetTasksUseCase(this.repository);

  // Fungsi 'call' ini adalah pintasan agar class-nya bisa dipanggil seperti fungsi
  RxList<TaskModel> call() {
    return repository.getTasks();
  }
}
