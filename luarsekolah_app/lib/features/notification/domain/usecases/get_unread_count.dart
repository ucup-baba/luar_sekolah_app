// lib/features/notification/domain/usecases/get_unread_count.dart

import 'package:luarsekolah_app/features/notification/domain/repositories/notification_repository.dart';

class GetUnreadCountUseCase {
  final NotificationRepository repository;
  GetUnreadCountUseCase(this.repository);

  int call() {
    return repository.getUnreadCount();
  }
}

