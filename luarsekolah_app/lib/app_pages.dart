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
import 'package:luarsekolah_app/features/notification/presentation/notification_binding.dart';
import 'package:luarsekolah_app/features/notification/presentation/screens/notification_page.dart';

// Kelas ini hanya untuk menyimpan nama rute
class AppRoutes {
  static const home = '/home';
  static const login = '/login';
  static const register = '/register';
  static const verification = '/verification';
  static const addClass = '/add-class';
  static const notifications = '/notifications';
}

// Kelas ini berisi daftar GetPage
class AppPages {
  // Tentukan rute awal di sini
  static const initial = AppRoutes.login;

  static final routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => RegistrationPage(),
      binding: RegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.verification,
      page: () => VerificationPage(),
      binding: VerificationBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.addClass,
      page: () => AddClassPage(),
      binding: AddClassBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationPage(),
      binding: NotificationBinding(),
    ),
  ];
}
