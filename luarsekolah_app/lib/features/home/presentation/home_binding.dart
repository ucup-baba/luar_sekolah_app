// lib/features/home/home_binding.dart
import 'package:get/get.dart';

// Import Controllers Dasar
import 'package:luarsekolah_app/features/home/presentation/controllers/home_controller.dart';
import 'package:luarsekolah_app/features/home/presentation/controllers/kelasku_controller.dart';

// Import Bindings Fitur
import 'package:luarsekolah_app/features/todo/presentation/todo_binding.dart';
import 'package:luarsekolah_app/features/course/presentation/course_binding.dart';
import 'package:luarsekolah_app/features/profile/presentation/profile_binding.dart';
import 'package:luarsekolah_app/features/notification/presentation/notification_binding.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => KelaskuController());

    // LOAD MODUL
    TodoBinding().dependencies();
    CourseBinding().dependencies();
    ProfileBinding().dependencies();
    NotificationBinding().dependencies(); // Load notification dependencies for beranda_tab
  }
}
