// lib/features/home/add_class/add_class_binding.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/course/presentation/controllers/add_class_controller.dart';

class AddClassBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddClassController>(() => AddClassController());
  }
}
