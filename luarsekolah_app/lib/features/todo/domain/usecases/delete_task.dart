import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class DeleteTaskUseCase {
  final TodoRepository repository;
  DeleteTaskUseCase(this.repository);
  Future<void> call(String id) {
    return repository.deleteTask(id);
  }
}
