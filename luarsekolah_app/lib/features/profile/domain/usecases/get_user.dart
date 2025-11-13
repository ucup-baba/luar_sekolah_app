import 'package:luarsekolah_app/features/profile/domain/entities/user_model.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/profile_repository.dart';

class GetUserUseCase {
  final ProfileRepository repository;
  GetUserUseCase(this.repository);

  Future<UserModel> call() {
    return repository.getUser();
  }
}
