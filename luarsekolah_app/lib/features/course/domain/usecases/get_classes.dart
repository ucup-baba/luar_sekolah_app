import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

class GetClassesUseCase {
  final CourseRepository repository;
  GetClassesUseCase(this.repository);

  RxList<ClassModel> call() {
    return repository.getClasses();
  }
}
