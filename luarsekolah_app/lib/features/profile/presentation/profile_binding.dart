import 'package:get/get.dart';
import 'package:luarsekolah_app/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/delete_profile_image.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/get_user.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_profile_image.dart';
import 'package:luarsekolah_app/features/profile/domain/usecases/update_user.dart';
import 'package:luarsekolah_app/features/profile/presentation/controllers/akun_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Repository
    Get.lazyPut<ProfileRepository>(() => ProfileRepositoryImpl());

    // 2. Use Cases
    Get.lazyPut(() => GetUserUseCase(Get.find()));
    Get.lazyPut(() => UpdateUserUseCase(Get.find()));
    Get.lazyPut(() => UpdateProfileImageUseCase(Get.find()));
    Get.lazyPut(() => DeleteProfileImageUseCase(Get.find()));

    // 3. Controller
    Get.lazyPut<AkunController>(() => AkunController());
  }
}
