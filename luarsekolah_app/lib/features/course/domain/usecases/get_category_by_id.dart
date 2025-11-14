import 'package:luarsekolah_app/features/course/domain/entities/class_category_model.dart';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

class GetCategoryByIdUseCase {
  final CourseRepository repository;
  GetCategoryByIdUseCase(this.repository);

  ClassCategoryModel call(String id) {
    return repository.getCategoryById(id);
  }
}
