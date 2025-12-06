// lib/features/notification/data/repositories/notification_repository_impl.dart

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luarsekolah_app/features/notification/domain/entities/notification_model.dart';
import 'package:luarsekolah_app/features/notification/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final _storage = GetStorage();
  final String _storageKey = 'notifications';

  final RxList<NotificationModel> _notifications = <NotificationModel>[].obs;

  NotificationRepositoryImpl() {
    _loadNotifications();
  }

  void _loadNotifications() {
    final storedList = _storage.read<List>(_storageKey) ?? [];
    _notifications.value = storedList
        .map((json) => NotificationModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
    // Sort by createdAt descending (newest first)
    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _saveNotifications() async {
    await _storage.write(
      _storageKey,
      _notifications.map((n) => n.toJson()).toList(),
    );
  }

  @override
  RxList<NotificationModel> getNotifications() => _notifications;

  @override
  Future<void> addNotification(NotificationModel notification) async {
    _notifications.insert(0, notification); // Add to beginning (newest first)
    await _saveNotifications();
    _notifications.refresh();
  }

  @override
  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveNotifications();
      _notifications.refresh();
    }
  }

  @override
  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    await _saveNotifications();
    _notifications.refresh();
  }

  @override
  Future<void> deleteNotification(String id) async {
    _notifications.removeWhere((n) => n.id == id);
    await _saveNotifications();
    _notifications.refresh();
  }

  @override
  Future<void> clearAllNotifications() async {
    _notifications.clear();
    await _saveNotifications();
    _notifications.refresh();
  }

  @override
  int getUnreadCount() {
    return _notifications.where((n) => !n.isRead).length;
  }
}

