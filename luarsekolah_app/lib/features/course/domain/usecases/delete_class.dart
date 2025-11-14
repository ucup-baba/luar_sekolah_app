import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

class DeleteClassUseCase {
  final CourseRepository repository;
  DeleteClassUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteClass(id);
  }
}
