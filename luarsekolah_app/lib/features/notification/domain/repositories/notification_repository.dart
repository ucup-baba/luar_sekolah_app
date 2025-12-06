// lib/features/notification/domain/repositories/notification_repository.dart

import 'package:get/get.dart';
import 'package:luarsekolah_app/features/notification/domain/entities/notification_model.dart';

abstract class NotificationRepository {
  RxList<NotificationModel> getNotifications();
  Future<void> addNotification(NotificationModel notification);
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String id);
  Future<void> clearAllNotifications();
  int getUnreadCount();
}

