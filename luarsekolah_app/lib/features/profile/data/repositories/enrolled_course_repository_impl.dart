import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';
import 'package:luarsekolah_app/features/profile/domain/repositories/enrolled_course_repository.dart';
import 'package:luarsekolah_app/core/services/local_notification_service.dart';
import 'package:luarsekolah_app/features/course/domain/usecases/get_classes.dart';

class EnrolledCourseRepositoryImpl implements EnrolledCourseRepository {
  final _storage = GetStorage();
  final String _storageKey = 'myClassProgress';

  final RxMap<String, double> _enrolledCourses = <String, double>{}.obs;

  EnrolledCourseRepositoryImpl() {
    // Muat data lama dari storage
    final storedMap = _storage.read<Map<String, dynamic>>(_storageKey) ?? {};
    _enrolledCourses.value = storedMap.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );
  }

  @override
  RxMap<String, double> getEnrolledCourses() {
    return _enrolledCourses;
  }

  @override
  Future<void> enrollInCourse(String classId) async {
    if (_enrolledCourses.containsKey(classId)) {
      try {
        if (Get.context != null && Get.overlayContext != null) {
          Get.snackbar(
            "Gagal",
            "Anda sudah memiliki kelas ini.",
            backgroundColor: Colors.red,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        debugPrint('Error showing snackbar: $e');
      }
    } else {
      _enrolledCourses[classId] = 0.0;
      await _saveToStorage();
      
      // Show snackbar
      try {
        if (Get.context != null && Get.overlayContext != null) {
          Get.snackbar(
            "Berhasil!",
            "Kelas berhasil ditambahkan ke Kelasku.",
            backgroundColor: Colors.green,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        debugPrint('Error showing snackbar: $e');
      }
      
      // Send notification for class purchase
      try {
        final getClasses = Get.find<GetClassesUseCase>();
        final classes = getClasses();
        final purchasedClass = classes.firstWhereOrNull((c) => c.id == classId);
        if (purchasedClass != null) {
          LocalNotificationService().showClassPurchasedNotification(purchasedClass.name);
        }
      } catch (e) {
        debugPrint('Error sending purchase notification: $e');
      }
    }
  }

  @override
  Future<void> updateCourseProgress(String classId, double newProgress) async {
    if (_enrolledCourses.containsKey(classId)) {
      _enrolledCourses[classId] = newProgress;
      await _saveToStorage();
    }
  }

  Future<void> _saveToStorage() async {
    await _storage.write(_storageKey, _enrolledCourses);
  }
}
