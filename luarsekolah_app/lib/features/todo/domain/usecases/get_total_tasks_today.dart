import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class GetTotalTasksTodayUseCase {
  final TodoRepository repository;
  GetTotalTasksTodayUseCase(this.repository);
  int call() {
    return repository.getTotalTasksToday();
  }
}
