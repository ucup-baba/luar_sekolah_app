// lib/features/home/home_binding.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/home/akun_controller.dart'; // <-- 1. IMPORT
import 'package:luarsekolah_app/features/home/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<AkunController>(() => AkunController()); // <-- 2. PASTIKAN INI ADA
  }
}