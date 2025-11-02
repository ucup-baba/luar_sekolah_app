import 'package:get/get.dart';
import 'package:luarsekolah_app/features/login/login_controller.dart'; // Sesuaikan path

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController());
  }
}
