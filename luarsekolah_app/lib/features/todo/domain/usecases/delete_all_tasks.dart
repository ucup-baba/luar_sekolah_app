import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class DeleteAllTasksUseCase {
  final TodoRepository repository;
  DeleteAllTasksUseCase(this.repository);
  Future<void> call() {
    return repository.deleteAllTasks();
  }
}
