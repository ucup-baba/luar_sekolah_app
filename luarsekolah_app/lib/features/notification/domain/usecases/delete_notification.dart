// lib/features/notification/domain/usecases/delete_notification.dart

import 'package:luarsekolah_app/features/notification/domain/repositories/notification_repository.dart';

class DeleteNotificationUseCase {
  final NotificationRepository repository;
  DeleteNotificationUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteNotification(id);
  }
}

class ClearAllNotificationsUseCase {
  final NotificationRepository repository;
  ClearAllNotificationsUseCase(this.repository);

  Future<void> call() {
    return repository.clearAllNotifications();
  }
}

