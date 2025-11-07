import 'package:luarsekolah_app/domain/todo/repositories/todo_repository.dart';

class GetTotalTasksTodayUseCase {
  final TodoRepository repository;
  GetTotalTasksTodayUseCase(this.repository);
  int call() {
    return repository.getTotalTasksToday();
  }
}
