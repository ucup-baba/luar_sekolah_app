// lib/domain/todo/usecases/get_categories.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/domain/todo/entities/category_model.dart';
import 'package:luarsekolah_app/domain/todo/repositories/todo_repository.dart';

class GetCategoriesUseCase {
  final TodoRepository repository;

  GetCategoriesUseCase(this.repository);

  RxList<CategoryModel> call() {
    return repository.getCategories();
  }
}
