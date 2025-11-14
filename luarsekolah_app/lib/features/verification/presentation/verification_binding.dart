import 'package:get/get.dart';
import 'package:luarsekolah_app/features/verification/presentation/controllers/verification_controller.dart';

class VerificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VerificationController>(() => VerificationController());
  }
}
