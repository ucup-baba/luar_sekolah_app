import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/app_pages.dart';

// Import Service
import 'package:luarsekolah_app/service/auth_service.dart';
import 'package:luarsekolah_app/service/user_service.dart';
import 'package:luarsekolah_app/service/todo_service.dart';
import 'package:luarsekolah_app/service/class_service.dart';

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

import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(); // Inisialisasi GetStorage
  Get.put(AuthService());
  Get.put(UserService());
  Get.put(TodoService());
  Get.put(ClassService());

  runApp(
    GetMaterialApp(
      title: 'Luar Sekolah App',
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
      // --- PENTING UNTUK DATE FORMAT BAHASA INDONESIA ---
      locale: const Locale('id', 'ID'), // Mengatur lokal aplikasi ke Indonesia
      fallbackLocale: const Locale('en', 'US'), // Lokal fallback
      localizationsDelegates: const [
        // Delegasi untuk mendukung lokal
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        // Daftar lokal yang didukung
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
    ),
  ); // Akhir runApp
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
