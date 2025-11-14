import 'package:get/get.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/enrolled_course_repository.dart';

class GetEnrolledCoursesUseCase {
  final EnrolledCourseRepository repository;
  GetEnrolledCoursesUseCase(this.repository);

  RxMap<String, double> call() {
    return repository.getEnrolledCourses();
  }
}
