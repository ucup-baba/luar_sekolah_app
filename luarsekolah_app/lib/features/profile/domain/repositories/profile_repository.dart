import 'package:luarsekolah_app/features/profile/domain/entities/user_model.dart';

abstract class ProfileRepository {
  // Mengambil data user
  Future<UserModel> getUser();

  // Menyimpan data form (nama, alamat, dll)
  Future<void> updateUser(UserModel user);

  // Menyimpan foto profil
  Future<void> updateProfileImage(String path);

  // Menghapus foto profil
  Future<void> deleteProfileImage();
}
