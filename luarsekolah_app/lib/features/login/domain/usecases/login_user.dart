import 'package:luarsekolah_app/features/login/domain/repositories/login_repository.dart';

class LoginUserUseCase {
  final LoginRepository repository;

  LoginUserUseCase(this.repository);

  Future<void> call({required String email, required String password}) {
    return repository.login(email: email, password: password);
  }

  Future<void> loginWithGoogle() {
    return repository.loginWithGoogle();
  }
}
