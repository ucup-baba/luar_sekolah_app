// lib/domain/todo/usecases/get_tasks.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class GetTasksUseCase {
  final TodoRepository repository;
  GetTasksUseCase(this.repository);

  // Ubah call agar menerima parameter
  Future<List<TaskModel>> call({int limit = 10, TaskModel? lastTask}) {
    return repository.getTasks(limit: limit, lastTask: lastTask);
  }
}
