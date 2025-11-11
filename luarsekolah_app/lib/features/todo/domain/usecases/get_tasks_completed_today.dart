import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class GetTasksCompletedTodayUseCase {
  final TodoRepository repository;

  GetTasksCompletedTodayUseCase(this.repository);
  int call() {
    return repository.getTotalTasksToday();
  }
}
