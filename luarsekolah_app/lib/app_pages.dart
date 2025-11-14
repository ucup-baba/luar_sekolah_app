// lib/app_pages.dart
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/home/presentation/home_binding.dart';
import 'package:luarsekolah_app/features/home/presentation/screens/home_page.dart';
import 'package:luarsekolah_app/features/login/presentation/login_binding.dart';
import 'package:luarsekolah_app/features/login/presentation/screens/login_page.dart';
import 'package:luarsekolah_app/features/register/presentation/register_binding.dart';
import 'package:luarsekolah_app/features/register/presentation/screens/register_page.dart';
import 'package:luarsekolah_app/features/verification/presentation/verification_binding.dart';
import 'package:luarsekolah_app/features/verification/presentation/screens/verification_page.dart';
import 'package:luarsekolah_app/features/course/presentation/add_class_binding.dart';
import 'package:luarsekolah_app/features/course/presentation/screens/add_class_page.dart';
// Import Scaffold untuk halaman home

// Kelas ini hanya untuk menyimpan nama rute
class AppRoutes {
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const VERIFICATION = '/verification';
  static const ADD_CLASS = '/add-class';
}

// Kelas ini berisi daftar GetPage
class AppPages {
  // Tentukan rute awal di sini
  static const INITIAL = AppRoutes.LOGIN;

  static final routes = [
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => RegistrationPage(),
      binding: RegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.VERIFICATION,
      page: () => VerificationPage(),
      binding: VerificationBinding(),
    ),
    GetPage(
      name: AppRoutes.HOME,
      page: () => const HomePage(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.ADD_CLASS,
      page: () => AddClassPage(),
      binding: AddClassBinding(),
    ),

    // Halaman placeholder '/home' yang Anda buat di login controller
    // tidak diperlukan lagi karena kita sudah mendaftarkan
    // '/home' yang asli di atas.
  ];
}
