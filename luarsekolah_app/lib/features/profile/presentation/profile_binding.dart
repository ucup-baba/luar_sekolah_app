import 'package:get/get.dart';
import 'package:luarsekolah_app/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/delete_profile_image.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/get_user.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_profile_image.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_user.dart';
import 'package:luarsekolah_app/features/profile/presentation/controllers/akun_controller.dart';

import 'package:luarsekolah_app/features/profile/data/repositories/enrolled_course_repository_impl.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/enrolled_course_repository.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/get_enrolled_courses.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/enroll_in_course.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_course_progress.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Repository
    Get.lazyPut<ProfileRepository>(() => ProfileRepositoryImpl());

    // 2. Use Cases
    Get.lazyPut(() => GetUserUseCase(Get.find()));
    Get.lazyPut(() => UpdateUserUseCase(Get.find()));
    Get.lazyPut(() => UpdateProfileImageUseCase(Get.find()));
    Get.lazyPut(() => DeleteProfileImageUseCase(Get.find()));

    // 3. Controller
    Get.lazyPut<AkunController>(() => AkunController());
    Get.lazyPut<EnrolledCourseRepository>(() => EnrolledCourseRepositoryImpl());
    Get.lazyPut(() => GetEnrolledCoursesUseCase(Get.find()));
    Get.lazyPut(() => EnrollInCourseUseCase(Get.find()));
    Get.lazyPut(() => UpdateCourseProgressUseCase(Get.find()));
  }
}
