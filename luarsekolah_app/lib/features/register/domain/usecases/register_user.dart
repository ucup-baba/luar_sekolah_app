import 'package:luarsekolah_app/features/register/domain/repositories/register_repository.dart';

class RegisterUserUseCase {
  final RegisterRepository repository;

  RegisterUserUseCase(this.repository);

  Future<void> call({
    required String name,
    required String email,
    required String whatsapp,
    required String password,
  }) {
    return repository.register(
      name: name,
      email: email,
      whatsapp: whatsapp,
      password: password,
    );
  }

  Future<void> registerWithGoogle() {
    return repository.registerWithGoogle();
  }
}
