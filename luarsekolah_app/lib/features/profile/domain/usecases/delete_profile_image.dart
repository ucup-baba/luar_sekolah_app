import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';

class DeleteProfileImageUseCase {
  final ProfileRepository repository;
  DeleteProfileImageUseCase(this.repository);

  Future<void> call() {
    return repository.deleteProfileImage();
  }
}
