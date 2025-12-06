import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/app_pages.dart';

// Import Service
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Import Notification Services
import 'package:luarsekolah_app/core/services/local_notification_service.dart';
import 'package:luarsekolah_app/core/services/fcm_service.dart';
import 'package:luarsekolah_app/features/notification/presentation/notification_binding.dart';

// Import Fitur-fitur
import 'package:luarsekolah_app/features/register/presentation/register_binding.dart';
import 'package:luarsekolah_app/features/register/presentation/screens/register_page.dart';
import 'package:luarsekolah_app/features/verification/presentation/verification_binding.dart';
import 'package:luarsekolah_app/features/verification/presentation/screens/verification_page.dart';
import 'package:luarsekolah_app/features/login/presentation/login_binding.dart';
import 'package:luarsekolah_app/features/login/presentation/screens/login_page.dart';
// --- BARU: Import Home ---
import 'package:luarsekolah_app/features/home/presentation/home_binding.dart';
import 'package:luarsekolah_app/features/home/presentation/screens/home_page.dart';

import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(); // Inisialisasi GetStorage
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize notification dependencies
  initNotificationDependencies();

  // Initialize Local Notifications
  await LocalNotificationService().initialize();

  // Initialize FCM
  await FCMService().initialize();

  // Subscribe to general notifications topic
  await FCMService().subscribeToTopic('general');

  runApp(
    GetMaterialApp(
      title: 'Luar Sekolah App',
      initialRoute: AppPages.initial,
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
  const MyApp({super.key});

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
