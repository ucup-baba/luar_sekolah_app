// lib/domain/todo/usecases/get_categories.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/todo/domain/entities/category_model.dart';
import 'package:luarsekolah_app/features/todo/domain/repositories/todo_repository.dart';

class GetTodoCategoriesUseCase {
  final TodoRepository repository;

  GetTodoCategoriesUseCase(this.repository);

  RxList<CategoryModel> call() {
    return repository.getCategories();
  }
}
