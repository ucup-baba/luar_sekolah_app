// lib/features/home/home_binding.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/home/akun_controller.dart'; // <-- 1. IMPORT
import 'package:luarsekolah_app/features/home/home_controller.dart';
import 'todo_controller.dart';
import 'kelas_controller.dart';
import 'kelasku_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<AkunController>(() => AkunController());
    Get.lazyPut<TodoController>(() => TodoController());
    Get.lazyPut<KelasController>(() => KelasController());
    Get.lazyPut<KelaskuController>(() => KelaskuController());
  }
}
