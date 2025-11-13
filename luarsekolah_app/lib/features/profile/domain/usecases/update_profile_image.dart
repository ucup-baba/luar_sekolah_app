import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';

class UpdateProfileImageUseCase {
  final ProfileRepository repository;
  UpdateProfileImageUseCase(this.repository);

  Future<void> call(String path) {
    return repository.updateProfileImage(path);
  }
}
