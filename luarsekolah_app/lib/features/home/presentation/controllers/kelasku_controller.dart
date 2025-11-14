// lib/features/home/presentation/controllers/kelasku_controller.dart
import 'package:get/get.dart';
// Import model dari 'course'
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';

// --- HAPUS IMPORT LAMA ---
// import 'package:luarsekolah_app/service/user_service.dart';

// --- IMPORT USE CASE YANG BENAR ---
import 'package:luarsekolah_app/features/course/domain/usecases/get_classes.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/get_enrolled_courses.dart';

// Import dialog
import 'package:luarsekolah_app/features/home/presentation/widgets/progress_slider_dialog.dart';

class KelaskuController extends GetxController {
  // --- 1. GANTI SERVICE DENGAN USE CASE ---
  final GetClassesUseCase getClassesUseCase = Get.find();
  final GetEnrolledCoursesUseCase getEnrolledCoursesUseCase = Get.find();
  // final UserService userService = Get.find(); (HAPUS)

  final RxList<ClassModel> myClasses = <ClassModel>[].obs;

  @override
  void onInit() {
    super.onInit();

    // --- 2. DENGARKAN PERUBAHAN PADA USE CASE ---
    // 'ever' akan mendengarkan Map progres di 'profile'
    ever(getEnrolledCoursesUseCase(), (_) => _filterMyClasses());
    // 'ever' akan mendengarkan List kelas di 'course'
    ever(getClassesUseCase(), (_) => _filterMyClasses());

    _filterMyClasses();
  }

  void _filterMyClasses() {
    // Ambil semua kelas
    final all = getClassesUseCase();
    // --- 3. AMBIL ID DARI USE CASE ---
    final myIds = getEnrolledCoursesUseCase().keys;

    // Filter 'all' berdasarkan 'myIds'
    myClasses.value = all.where((c) => myIds.contains(c.id)).toList();
  }

  void showProgressSlider(ClassModel kelas) {
    Get.dialog(ProgressSliderDialog(kelas: kelas));
  }
}
