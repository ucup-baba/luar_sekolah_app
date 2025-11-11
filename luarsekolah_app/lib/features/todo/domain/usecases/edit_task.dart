import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class EditTaskUseCase {
  final TodoRepository repository;
  EditTaskUseCase(this.repository);
  Future<void> call({
    required String id,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String categoryId,
  }) {
    return repository.editTask(
      id: id,
      title: title,
      startTime: startTime,
      endTime: endTime,
      categoryId: categoryId,
    );
  }
}
