import 'package:luarsekolah_app/domain/todo/repositories/todo_repository.dart';
import 'package:luarsekolah_app/domain/todo/entities/category_model.dart';

class GetCategoryByIdUseCase {
  final TodoRepository repository;

  GetCategoryByIdUseCase(this.repository);
  CategoryModel call(String id) {
    return repository.getCategoryById(id);
  }
}
