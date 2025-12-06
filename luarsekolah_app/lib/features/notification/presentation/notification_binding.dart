// lib/features/notification/presentation/notification_binding.dart

import 'package:get/get.dart';
import 'package:luarsekolah_app/features/notification/data/repositories/notification_repository_impl.dart';
import 'package:luarsekolah_app/features/notification/domain/repositories/notification_repository.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/get_notifications.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/add_notification.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/mark_notification_read.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/delete_notification.dart';
import 'package:luarsekolah_app/features/notification/domain/usecases/get_unread_count.dart';
import 'package:luarsekolah_app/features/notification/presentation/controllers/notification_controller.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    // Repository (singleton)
    if (!Get.isRegistered<NotificationRepository>()) {
      Get.put<NotificationRepository>(NotificationRepositoryImpl(), permanent: true);
    }

    // Use Cases - check if already registered to avoid duplicates
    if (!Get.isRegistered<GetNotificationsUseCase>()) {
      Get.lazyPut(() => GetNotificationsUseCase(Get.find()));
    }
    if (!Get.isRegistered<AddNotificationUseCase>()) {
      Get.lazyPut(() => AddNotificationUseCase(Get.find()));
    }
    if (!Get.isRegistered<MarkNotificationReadUseCase>()) {
      Get.lazyPut(() => MarkNotificationReadUseCase(Get.find()));
    }
    if (!Get.isRegistered<MarkAllNotificationsReadUseCase>()) {
      Get.lazyPut(() => MarkAllNotificationsReadUseCase(Get.find()));
    }
    if (!Get.isRegistered<DeleteNotificationUseCase>()) {
      Get.lazyPut(() => DeleteNotificationUseCase(Get.find()));
    }
    if (!Get.isRegistered<ClearAllNotificationsUseCase>()) {
      Get.lazyPut(() => ClearAllNotificationsUseCase(Get.find()));
    }
    if (!Get.isRegistered<GetUnreadCountUseCase>()) {
      Get.lazyPut(() => GetUnreadCountUseCase(Get.find()));
    }

    // Controller
    if (!Get.isRegistered<NotificationController>()) {
      Get.lazyPut(() => NotificationController(
            getNotificationsUseCase: Get.find(),
            markNotificationReadUseCase: Get.find(),
            markAllNotificationsReadUseCase: Get.find(),
            deleteNotificationUseCase: Get.find(),
            clearAllNotificationsUseCase: Get.find(),
            getUnreadCountUseCase: Get.find(),
          ));
    }
  }
}

// Global binding for notification repository (call this in main.dart)
void initNotificationDependencies() {
  if (!Get.isRegistered<NotificationRepository>()) {
    Get.put<NotificationRepository>(NotificationRepositoryImpl(), permanent: true);
  }
  if (!Get.isRegistered<AddNotificationUseCase>()) {
    Get.put(AddNotificationUseCase(Get.find()), permanent: true);
  }
  if (!Get.isRegistered<GetUnreadCountUseCase>()) {
    Get.put(GetUnreadCountUseCase(Get.find()), permanent: true);
  }
  if (!Get.isRegistered<GetNotificationsUseCase>()) {
    Get.put(GetNotificationsUseCase(Get.find()), permanent: true);
  }
}

