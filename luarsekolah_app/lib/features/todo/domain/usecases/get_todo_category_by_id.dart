import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';

class GetTodoCategoryByIdUseCase {
  final TodoRepository repository;

  GetTodoCategoryByIdUseCase(this.repository);
  CategoryModel call(String id) {
    return repository.getCategoryById(id);
  }
}
