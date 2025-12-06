// lib/features/notification/presentation/controllers/notification_controller.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/notification/domain/entities/notification_model.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/get_notifications.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/mark_notification_read.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/delete_notification.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/get_unread_count.dart';

class NotificationController extends GetxController {
  final GetNotificationsUseCase getNotificationsUseCase;
  final MarkNotificationReadUseCase markNotificationReadUseCase;
  final MarkAllNotificationsReadUseCase markAllNotificationsReadUseCase;
  final DeleteNotificationUseCase deleteNotificationUseCase;
  final ClearAllNotificationsUseCase clearAllNotificationsUseCase;
  final GetUnreadCountUseCase getUnreadCountUseCase;

  NotificationController({
    required this.getNotificationsUseCase,
    required this.markNotificationReadUseCase,
    required this.markAllNotificationsReadUseCase,
    required this.deleteNotificationUseCase,
    required this.clearAllNotificationsUseCase,
    required this.getUnreadCountUseCase,
  });

  RxList<NotificationModel> get notifications => getNotificationsUseCase();
  
  final unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _updateUnreadCount();
    // Listen to changes in notifications
    ever(notifications, (_) => _updateUnreadCount());
  }

  void _updateUnreadCount() {
    unreadCount.value = getUnreadCountUseCase();
  }

  Future<void> markAsRead(String id) async {
    await markNotificationReadUseCase(id);
    _updateUnreadCount();
  }

  Future<void> markAllAsRead() async {
    await markAllNotificationsReadUseCase();
    _updateUnreadCount();
    _showSafeSnackbar(
      'Berhasil',
      'Semua notifikasi telah ditandai sudah dibaca.',
      backgroundColor: Colors.green,
    );
  }

  Future<void> deleteNotification(String id) async {
    await deleteNotificationUseCase(id);
    _updateUnreadCount();
    _showSafeSnackbar(
      'Terhapus',
      'Notifikasi berhasil dihapus.',
      backgroundColor: Colors.red,
    );
  }

  Future<void> clearAllNotifications() async {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Hapus Semua Notifikasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text('Anda yakin ingin menghapus semua notifikasi?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await clearAllNotificationsUseCase();
              _updateUnreadCount();
              await Future.delayed(Duration(milliseconds: 300));
              _showSafeSnackbar(
                'Berhasil',
                'Semua notifikasi telah dihapus.',
                backgroundColor: Colors.green,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Hapus Semua'),
          ),
        ],
      ),
    );
  }

  IconData getNotificationIcon(String type) {
    switch (type) {
      case 'todo_reminder':
        return Icons.alarm;
      case 'todo_completed':
        return Icons.check_circle;
      case 'class_purchased':
        return Icons.shopping_cart;
      case 'new_class':
        return Icons.school;
      default:
        return Icons.notifications;
    }
  }

  Color getNotificationColor(String type) {
    switch (type) {
      case 'todo_reminder':
        return Colors.orange;
      case 'todo_completed':
        return Colors.green;
      case 'class_purchased':
        return Color(0xFF667EEA);
      case 'new_class':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  void _showSafeSnackbar(
    String title,
    String message, {
    Color backgroundColor = Colors.blue,
  }) {
    try {
      if (Get.context != null && Get.overlayContext != null) {
        Get.snackbar(
          title,
          message,
          backgroundColor: backgroundColor,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 2),
        );
      }
    } catch (e) {
      debugPrint('Error showing snackbar: $e');
    }
  }
}

