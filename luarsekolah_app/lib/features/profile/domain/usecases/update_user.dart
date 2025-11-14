import 'package:luarsekolah_app/features/profile/domain/entities/user_model.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';

class UpdateUserUseCase {
  final ProfileRepository repository;
  UpdateUserUseCase(this.repository);

  Future<void> call(UserModel user) {
    return repository.updateUser(user);
  }
}
