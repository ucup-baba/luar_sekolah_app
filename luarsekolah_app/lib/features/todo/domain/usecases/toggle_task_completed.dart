import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class ToggleTaskCompletedUseCase {
  final TodoRepository repository;
  ToggleTaskCompletedUseCase(this.repository);

  Future<void> call(String id) {
    return repository.toggleTaskCompleted(id);
  }
}
