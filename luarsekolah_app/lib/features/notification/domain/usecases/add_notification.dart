// lib/features/notification/domain/usecases/add_notification.dart

import 'package:luarsekolah_app/features/notification/domain/entities/notification_model.dart';
import 'package:luarsekolah_app/features/notification/domain/repositories/notification_repository.dart';

class AddNotificationUseCase {
  final NotificationRepository repository;
  AddNotificationUseCase(this.repository);

  Future<void> call(NotificationModel notification) {
    return repository.addNotification(notification);
  }
}

