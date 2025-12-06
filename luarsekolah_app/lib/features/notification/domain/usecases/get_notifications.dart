// lib/features/notification/domain/usecases/get_notifications.dart

import 'package:get/get.dart';
import 'package:luarsekolah_app/features/notification/domain/entities/notification_model.dart';
import 'package:luarsekolah_app/features/notification/domain/repositories/notification_repository.dart';

class GetNotificationsUseCase {
  final NotificationRepository repository;
  GetNotificationsUseCase(this.repository);

  RxList<NotificationModel> call() {
    return repository.getNotifications();
  }
}

