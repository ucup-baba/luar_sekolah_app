import 'package:luarsekolah_app/features/profile/domain/repositories/enrolled_course_repository.dart';

class EnrollInCourseUseCase {
  final EnrolledCourseRepository repository;
  EnrollInCourseUseCase(this.repository);

  Future<void> call(String classId) {
    return repository.enrollInCourse(classId);
  }
}
