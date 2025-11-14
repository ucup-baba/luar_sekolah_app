// lib/features/course/presentation/course_binding.dart
import 'package:get/get.dart';

// Import Data & Domain
import 'package:luarsekolah_app/features/course/data/repositories/course_repository_impl.dart';
import 'package:luarsekolah_app/features/course/domain/repositories/course_repository.dart';

// Import Use Cases
import 'package:luarsekolah_app/features/course/domain/usecases/add_category.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/add_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/delete_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/edit_class.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_categories.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_category_by_id.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_classes.dart';

// Import Controller
import 'package:luarsekolah_app/features/course/presentation/controllers/kelas_controller.dart';

class CourseBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Repository
    Get.lazyPut<CourseRepository>(() => CourseRepositoryImpl());

    // 2. Use Cases
    Get.lazyPut(() => GetClassesUseCase(Get.find()));
    Get.lazyPut(() => GetCategoriesUseCase(Get.find()));
    Get.lazyPut(() => GetCategoryByIdUseCase(Get.find()));
    Get.lazyPut(() => AddCategoryUseCase(Get.find()));
    Get.lazyPut(() => AddClassUseCase(Get.find()));
    Get.lazyPut(() => EditClassUseCase(Get.find()));
    Get.lazyPut(() => DeleteClassUseCase(Get.find()));

    // 3. Controller (Untuk Tab Kelas di Home)
    Get.lazyPut(() => KelasController());
  }
}
