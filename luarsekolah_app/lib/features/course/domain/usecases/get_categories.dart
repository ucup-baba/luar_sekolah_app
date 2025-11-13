import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

class GetCategoriesUseCase {
  final CourseRepository repository;
  GetCategoriesUseCase(this.repository);

  RxList<ClassCategoryModel> call() {
    return repository.getCategories();
  }
}
