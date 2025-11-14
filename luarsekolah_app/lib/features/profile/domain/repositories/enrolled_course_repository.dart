import 'package:get/get.dart';

// Kontrak untuk data "Kelas yang Diikuti"
abstract class EnrolledCourseRepository {
  // Mengembalikan Map reaktif <ClassID, ProgressPercent>
  RxMap<String, double> getEnrolledCourses();

  // Menambah kelas ke daftar dengan progres 0.0
  Future<void> enrollInCourse(String classId);

  // Meng-update progres
  Future<void> updateCourseProgress(String classId, double newProgress);
}
