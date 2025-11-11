// lib/domain/todo/usecases/add_task.dart
import 'package:luarsekolah_app/features/todo/domain/entities/task_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class AddTaskUseCase {
  final TodoRepository repository;

  AddTaskUseCase(this.repository);

  Future<void> call({
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) {
    return repository.addTask(
      title: title,
      startTime: startTime,
      endTime: endTime,
      categoryId: categoryId,
    );
  }
}
