import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// 1. BACKGROUND HANDLER (Wajib di luar class & top-level)
// Fungsi ini akan jalan saat aplikasi MATI/BACKGROUND dan ada notifikasi masuk
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Menangani pesan background: ${message.messageId}");
  // Di sini Anda tidak bisa menggunakan GetX atau Context, karena UI tidak aktif.
}

class NotificationService extends GetxService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Singleton helper
  static NotificationService get to => Get.find();

  Future<void> init() async {
    // 2. Minta Izin Notifikasi (Penting untuk Android 13+ & iOS)
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('Izin notifikasi diberikan');
    }

    // 3. Dapatkan Token FCM (Ini "Alamat" HP Anda)
    // Token ini nanti dicopy untuk tes kirim pesan dari Firebase Console
    String? token = await _firebaseMessaging.getToken();
    print("🔥 FCM TOKEN ANDA (Copy ini): $token");

    // 4. Setup Local Notifications (Agar notifikasi muncul saat app dibuka)
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(initSettings);

    // 5. Setup Channel Android (Wajib untuk notifikasi prioritas tinggi)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // ID harus sama dengan di AndroidManifest
      'High Importance Notifications', // Nama yang muncul di setting HP
      description: 'Channel ini untuk notifikasi penting.',
      importance: Importance.max,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // 6. LISTENERS (Pendengar Pesan)

    // A. Saat Aplikasi Dibuka (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Pesan diterima saat app dibuka: ${message.notification?.title}');

      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      // Tampilkan popup notifikasi lokal
      if (notification != null && android != null) {
        _localNotifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              icon: android.smallIcon,
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
        );
      }
    });

    // B. Saat Notifikasi Diklik (App terbuka dari background)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notifikasi diklik!');
      // Di sini bisa tambah logika navigasi, misal pindah ke halaman ToDo
    });
  }

  // Fungsi helper untuk notifikasi lokal manual (dari ToDo Controller)
  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          importance: Importance.max,
          priority: Priority.high,
        );
    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );
    await _localNotifications.show(0, title, body, platformDetails);
  }

  // Fungsi untuk menjadwalkan notifikasi
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    // Konversi waktu ke Zona Waktu Lokal
    // Pastikan waktu yang dijadwalkan belum lewat
    if (scheduledTime.isBefore(DateTime.now())) {
      // Jika waktu sudah lewat, tidak perlu dijadwalkan (atau bisa tambah logika lain)
      return;
    }

    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription: 'Notifikasi penting aplikasi',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),

      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,

      // Tidak ada lagi uiLocalNotificationDateInterpretation di versi baru
    );

    print("Notifikasi dijadwalkan untuk: $scheduledTime");
  }

  // Fungsi untuk membatalkan notifikasi (misal saat tugas dihapus/diedit)
  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }
}
