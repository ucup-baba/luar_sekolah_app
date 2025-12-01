abstract class RegisterRepository {
  Future<void> register({
    required String name,
    required String email,
    required String whatsapp,
    required String password,
  });
  Future<void> registerWithGoogle();
}
