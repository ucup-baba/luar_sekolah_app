// lib/core/services/local_notification_service.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:uuid/uuid.dart';
import 'package:luarsekolah_app/features/notification/domain/entities/notification_model.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/add_notification.dart';

class LocalNotificationService {
  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final Uuid _uuid = Uuid();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    // Android settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permission for Android 13+
    if (Platform.isAndroid) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    _isInitialized = true;
    debugPrint('LocalNotificationService initialized');
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Navigate to notification page
    if (response.payload != null) {
      Get.toNamed('/notifications');
    }
  }

  // Show immediate notification
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    String type = 'general',
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'luarsekolah_channel',
      'Luarsekolah Notifications',
      channelDescription: 'Notifications from Luarsekolah App',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final int notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await _notificationsPlugin.show(
      notificationId,
      title,
      body,
      details,
      payload: payload,
    );

    // Also save to notification list
    await _saveToNotificationList(title, body, type, payload);
  }

  // Schedule notification for later
  Future<void> scheduleNotification({
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    String type = 'todo_reminder',
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'luarsekolah_reminders',
      'Luarsekolah Reminders',
      channelDescription: 'Task reminders from Luarsekolah App',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final int notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    await _notificationsPlugin.zonedSchedule(
      notificationId,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );

    debugPrint('Scheduled notification for: $scheduledDate');
  }

  // Schedule todo reminder (30 minutes before)
  Future<void> scheduleTodoReminder({
    required String taskId,
    required String taskTitle,
    required DateTime taskStartTime,
  }) async {
    // Schedule 30 minutes before
    final reminderTime = taskStartTime.subtract(Duration(minutes: 30));
    
    // Only schedule if it's in the future
    if (reminderTime.isAfter(DateTime.now())) {
      await scheduleNotification(
        title: 'Pengingat Tugas',
        body: 'Tugas "$taskTitle" akan dimulai dalam 30 menit',
        scheduledDate: reminderTime,
        payload: 'task:$taskId',
        type: 'todo_reminder',
      );
    }
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  // Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  // Save notification to the list (so it appears in notification page)
  Future<void> _saveToNotificationList(
    String title,
    String body,
    String type,
    String? payload,
  ) async {
    try {
      final AddNotificationUseCase addNotification = Get.find();
      final notification = NotificationModel(
        id: _uuid.v4(),
        title: title,
        message: body,
        type: type,
        createdAt: DateTime.now(),
        payload: payload,
      );
      await addNotification(notification);
    } catch (e) {
      debugPrint('Error saving notification to list: $e');
    }
  }

  // Show class purchased notification
  Future<void> showClassPurchasedNotification(String className) async {
    await showNotification(
      title: 'Pembelian Berhasil',
      body: 'Selamat! Anda telah berhasil membeli kelas "$className"',
      type: 'class_purchased',
    );
  }

  // Show new class available notification
  Future<void> showNewClassNotification(String className) async {
    await showNotification(
      title: 'Kelas Baru Tersedia',
      body: 'Kelas baru "$className" telah ditambahkan. Yuk cek sekarang!',
      type: 'new_class',
    );
  }

  // Show task completed notification
  Future<void> showTaskCompletedNotification(String taskTitle) async {
    await showNotification(
      title: 'Tugas Selesai',
      body: 'Hebat! Anda telah menyelesaikan tugas "$taskTitle"',
      type: 'todo_completed',
    );
  }
}

