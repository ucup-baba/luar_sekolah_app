import 'package:get/get.dart';
import 'package:luarsekolah_app/features/login/data/repositories/login_repository_impl.dart';
import 'package:luarsekolah_app/features/login/domain/repositories/login_repository.dart';
import 'package:luarsekolah_app/features/login/domain/usecases/login_user.dart';
import 'package:luarsekolah_app/features/login/presentation/controllers/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Repository
    Get.lazyPut<LoginRepository>(() => LoginRepositoryImpl());

    // 2. Use Case
    Get.lazyPut(() => LoginUserUseCase(Get.find()));

    // 3. Controller - Use put with permanent to prevent deletion during Google Sign-In
    if (!Get.isRegistered<LoginController>()) {
      Get.put<LoginController>(LoginController(), permanent: true);
    }
  }
}
