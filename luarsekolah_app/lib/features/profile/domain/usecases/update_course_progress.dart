import 'package:luarsekolah_app/features/profile/domain/repositories/enrolled_course_repository.dart';

class UpdateCourseProgressUseCase {
  final EnrolledCourseRepository repository;
  UpdateCourseProgressUseCase(this.repository);

  Future<void> call(String classId, double newProgress) {
    return repository.updateCourseProgress(classId, newProgress);
  }
}
