import 'package:get/get.dart';
import 'package:luarsekolah_app/features/register/data/repositories/register_repository_impl.dart';
import 'package:luarsekolah_app/features/register/domain/repositories/register_repository.dart';
import 'package:luarsekolah_app/features/register/domain/usecases/register_user.dart';
import 'package:luarsekolah_app/features/register/presentation/controllers/register_controller.dart';

// --- 1. IMPORT PROFILE BINDING ---
import 'package:luarsekolah_app/features/profile/presentation/profile_binding.dart';

class RegistrationBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Repository
    Get.lazyPut<RegisterRepository>(() => RegisterRepositoryImpl());

    // 2. Use Case
    Get.lazyPut(() => RegisterUserUseCase(Get.find()));

    // 3. Controller
    Get.lazyPut<RegistrationController>(() => RegistrationController());

    // --- 4. TAMBAHKAN INI ---
    // Muat semua dependensi Profile (GetUserUseCase, UpdateUserUseCase, dll)
    // agar bisa dipakai oleh RegistrationController
    ProfileBinding().dependencies();
  }
}
