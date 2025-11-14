// lib/features/home/presentation/widgets/kelasku_tab.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// Import controller
import 'package:luarsekolah_app/features/home/presentation/controllers/kelasku_controller.dart';
// Import model dari 'course'
import 'package:luarsekolah_app/features/course/domain/entities/class_model.dart';

// --- 1. HAPUS IMPORT USER SERVICE ---
// import 'package:luarsekolah_app/service/user_service.dart';

// --- 2. IMPORT USE CASE YANG BARU DARI 'profile' ---
import 'package:luarsekolah_app/features/profile/domain/usecases/get_enrolled_courses.dart';

class KelaskuTab extends GetView<KelaskuController> {
  const KelaskuTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kelasku'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Obx(() {
        if (controller.myClasses.isEmpty) {
          return Center(
            child: Text(
              'Anda belum memiliki kelas.\nSilakan beli kelas terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: controller.myClasses.length,
          itemBuilder: (context, index) {
            final kelas = controller.myClasses[index];
            return _buildProgressCard(kelas, controller);
          },
        );
      }),
    );
  }

  // --- 3. PERBAIKI FUNGSI INI ---
  Widget _buildProgressCard(ClassModel kelas, KelaskuController controller) {
    // Ambil Use Case yang benar, BUKAN service lama
    final GetEnrolledCoursesUseCase getEnrolledCourses = Get.find();

    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          controller.showProgressSlider(kelas);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.file(
                File(kelas.thumbnailPath),
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(height: 140, color: Colors.grey[200]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kelas.name,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Progres Kelas:',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 4),
                  // Obx agar progres bar & persen update real-time
                  Obx(() {
                    // --- 4. GANTI CARA AMBIL DATA PROGRES ---
                    final progressMap =
                        getEnrolledCourses(); // Panggil Use Case
                    final progress = progressMap[kelas.id] ?? 0.0;
                    // ---
                    return Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.teal,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          '${(progress * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
