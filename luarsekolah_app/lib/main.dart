import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Import Service
import 'package:luarsekolah_app/service/auth_service.dart';
import 'package:luarsekolah_app/service/user_service.dart';

// Import Fitur-fitur
import 'package:luarsekolah_app/features/register/register_binding.dart';
import 'package:luarsekolah_app/features/register/register_page.dart';
import 'package:luarsekolah_app/features/verification/verification_binding.dart';
import 'package:luarsekolah_app/features/verification/verification_page.dart';
import 'package:luarsekolah_app/features/login/login_binding.dart';
import 'package:luarsekolah_app/features/login/login_page.dart';
// --- BARU: Import Home ---
import 'package:luarsekolah_app/features/home/home_binding.dart';
import 'package:luarsekolah_app/features/home/home_page.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(AuthService());
  Get.put(UserService());
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Luar Sekolah App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),

      initialRoute: '/login', // Atau bisa juga '/home' jika sudah login

      getPages: [
        GetPage(
          name: '/login',
          page: () => LoginPage(),
          binding: LoginBinding(),
        ),
        GetPage(
          name: '/register',
          page: () => RegistrationPage(),
          binding: RegistrationBinding(),
        ),
        GetPage(
          name: '/verification',
          page: () => VerificationPage(),
          binding: VerificationBinding(),
        ),

        // --- BARU: Home Page ---
        GetPage(
          name: '/home',
          page: () =>
              const HomePage(), // Gunakan const jika tidak ada variabel dinamis di constructor
          binding: HomeBinding(),
        ),
      ],
    );
  }
}
