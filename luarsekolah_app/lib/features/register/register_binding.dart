import 'package:get/get.dart';
import 'register_controller.dart';

class RegistrationBinding extends Bindings {
  @override
  void dependencies() {
    // Daftarkan controller-nya agar bisa diakses oleh View
    Get.lazyPut<RegistrationController>(() => RegistrationController());
  }
}
